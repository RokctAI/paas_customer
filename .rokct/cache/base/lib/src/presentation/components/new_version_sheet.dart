// Copyright (c) 2026 ROKCT INTELLIGENCE (PTY) LTD
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU Affero General Public License as published
// by the Free Software Foundation, version 3.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU Affero General Public License for more details.
//
// You should have received a copy of the GNU Affero General Public License
// along with this program. If not, see <https://www.gnu.org/licenses/>.

import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel, MissingPluginException, PlatformException;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/app_helpers.dart';
import '../../services/new_version.dart';
import '../../services/new_version_watch.dart';
import '../../services/tr_keys.dart';
import 'app_sheet.dart';
import 'whats_new_sheet.dart' show NoteText;

/// "New version available" (Ray, 2026-12-05): drawn on the shared sheet like
/// [WhatsNewSheet], with the release's notes and a download progress bar.
/// Only repo installs see it ([NewVersionCheck]); stores update their own.
class NewVersionSheet extends StatefulWidget {
  final NewVersion update;

  /// Starts at this fraction (0..1) instead of the offer. Renders only.
  final double? progress;

  /// Starts the download as soon as the sheet opens, as Update now would:
  /// the person tapped "Tap to download and install the update" on the
  /// phone's notification ([NewVersionWatch]).
  final bool autoStart;
  const NewVersionSheet({super.key, required this.update, this.progress, this.autoStart = false});

  static Future<void> show(BuildContext context, NewVersion update, {bool autoStart = false}) =>
      showAppSheet<void>(context, (_) => NewVersionSheet(update: update, autoStart: autoStart), scroll: false);

  /// Checks once and shows the sheet when a newer release exists.
  /// Also starts watching for the app coming back to the foreground, so a
  /// copy that lives in the background for days still hears about a new
  /// release (Ray 2026-12-12: v1.2.27 was never offered on v1.2.26).
  ///
  /// The first check of a run also keeps the phone checking while the app is
  /// closed ([NewVersionWatch], Ray 2026-12-20: a notification like
  /// Metrolist's). When the person came in from that notification
  /// ([startNow], or [NewVersionWatch.takeOpened]), the sheet starts the
  /// download at once.
  static Future<void> maybeShow(BuildContext context, {bool startNow = false}) async {
    if (_lastCheck == null) {
      unawaited(NewVersionDownload.resumeIfRunning().then((_) => NewVersionDownload.clearOld()));
      unawaited(NewVersionWatch.sync(repo: repo));
    }
    _ResumeCheck.watch(context);
    _lastCheck = DateTime.now();
    final tapped = startNow || await NewVersionWatch.takeOpened();
    final update = await NewVersionCheck.check(repo: repo);
    if (update == null || !context.mounted) return;
    if (_open || NewVersionDownload.running) return;
    _open = true;
    unawaited(NewVersionWatch.clear());
    try {
      await show(context, update, autoStart: tapped);
    } finally {
      _open = false;
    }
  }

  /// The repo asked for releases. Tests set it; apps get RELEASES_REPO.
  @visibleForTesting
  static String repo = NewVersionCheck.releasesRepo;

  /// Least time between two checks made on resume.
  static Duration resumeEvery = const Duration(minutes: 30);
  static DateTime? _lastCheck;
  static bool _open = false;

  /// Forgets the last check and stops watching for resume. Tests only.
  @visibleForTesting
  static void resetChecks() {
    _lastCheck = null;
    _open = false;
    _ResumeCheck.stop();
  }

  /// Hands a downloaded APK to Android's installer through the template's
  /// ApkInstallBridge. Answers "started", or "needs_permission" when Android
  /// first asks the person to allow installs from this app. Tests replace it;
  /// null makes the browser download the APK instead.
  static Future<String?> Function(File apk)? installApk = _installApk;

  static const _apkChannel = MethodChannel('rokct.base_sdk/apk_install');

  static Future<String?> _installApk(File apk) =>
      _apkChannel.invokeMethod<String>('install', {'path': apk.path});

  @override
  State<NewVersionSheet> createState() => _NewVersionSheetState();
}

/// Android's own download service (DownloadManager), reached through the
/// app template's ApkInstallBridge. It keeps the update coming while the
/// app is in the background or closed, picks up again after the network
/// drops, and draws its own progress notification (Ray 2026-12-18: leaving
/// the app sometimes stopped the download, and he wanted the progress in a
/// notification too). Tests replace it.
abstract class UpdateDownloads {
  const UpdateDownloads();

  /// Starts [url] into a file called [name]; answers its id, or null when
  /// this app's shell has no such service (an older template).
  Future<int?> enqueue(String url, String name, String title);

  /// Where download [id] stands.
  Future<UpdateDownloadStatus> status(int id);

  /// Stops download [id] and drops its file and notification.
  Future<void> remove(int id);
}

/// One look at a system download. [state] is pending, running, paused
/// (waiting for the network), done, failed, or gone (Android no longer
/// knows it, for instance after the person removed it from Downloads).
class UpdateDownloadStatus {
  final String state;
  final int got;
  final int total;
  final String? path;

  const UpdateDownloadStatus(this.state, {this.got = 0, this.total = -1, this.path});

  bool get going => state == 'pending' || state == 'running' || state == 'paused';
}

class _ChannelUpdateDownloads extends UpdateDownloads {
  const _ChannelUpdateDownloads();

  static const _channel = MethodChannel('rokct.base_sdk/apk_install');

  @override
  Future<int?> enqueue(String url, String name, String title) async {
    try {
      return await _channel.invokeMethod<int>('download', {'url': url, 'name': name, 'title': title});
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<UpdateDownloadStatus> status(int id) async {
    final m = await _channel.invokeMapMethod<String, Object?>('status', {'id': id});
    return UpdateDownloadStatus(
      (m?['state'] as String?) ?? 'gone',
      got: (m?['got'] as num?)?.toInt() ?? 0,
      total: (m?['total'] as num?)?.toInt() ?? -1,
      path: m?['path'] as String?,
    );
  }

  @override
  Future<void> remove(int id) => _channel.invokeMethod<void>('cancel', {'id': id});
}

/// The one update download, kept outside the sheet so closing the sheet
/// never stops it or loses its progress (Ray, 2026-12-09). Reopening the
/// sheet shows where it stands; only Cancel stops it.
///
/// On Android it runs in the system's download service ([system]), so it
/// also survives leaving or closing the app, and its id is kept so the next
/// start of the app shows it again ([resumeIfRunning]). Elsewhere, or on a
/// shell without that service, the app downloads it itself.
class NewVersionDownload {
  NewVersionDownload._();

  /// 0..1 while downloading; null when idle.
  static final progress = ValueNotifier<double?>(null);
  static final failed = ValueNotifier<bool>(false);
  static String? _url;

  /// The version being downloaded, for the nav line.
  static String? version;
  static CancelToken? _cancel;

  /// The system download service; null off Android. Tests set a fake.
  static UpdateDownloads? system = Platform.isAndroid ? const _ChannelUpdateDownloads() : null;

  /// How often a system download is looked at while it runs.
  static Duration pollEvery = const Duration(milliseconds: 500);

  static int? _systemId;
  static Timer? _poll;
  static bool _looking = false;
  static Completer<String?>? _done;

  /// The last download that stopped, so the nav's Try again can start it again.
  static String? _stoppedUrl;

  static const _keyId = 'update_download.id';
  static const _keyUrl = 'update_download.url';
  static const _keyVersion = 'update_download.version';

  static bool get running => _cancel != null || _systemId != null;

  static void cancel() {
    _cancel?.cancel();
    _cancel = null;
    final id = _systemId;
    if (id != null) {
      _stopFollowing();
      unawaited(system?.remove(id).catchError((_) {}));
      unawaited(_forget());
    }
    _url = null;
    progress.value = null;
  }

  /// Starts the download that stopped again, when there is one.
  static Future<String?> retry() async {
    final url = _stoppedUrl;
    if (url == null) return null;
    return start(url, version: version);
  }

  /// The finished download, kept so a second try installs it without
  /// downloading again (Ray, 2026-12-12: after allowing installs, nothing
  /// happened). Null until a download completes.
  static final ready = ValueNotifier<File?>(null);
  static String? _readyUrl;
  static bool _waitingForPermission = false;
  static bool _installOnResume = false;
  static _InstallResume? _resume;

  /// Starts [url], or carries on if it is already going. Resolves the
  /// installer's answer, or null when cancelled or failed. A file this
  /// session already downloaded from [url] goes straight to the installer.
  static Future<String?> start(String url, {String? version}) async {
    if (running && _url == url) return null;
    final have = ready.value;
    if (have != null && _readyUrl == url && have.existsSync()) return install();
    cancel();
    _url = url;
    NewVersionDownload.version = version;
    failed.value = false;
    _stoppedUrl = null;
    progress.value = 0;
    final name = Uri.parse(url).pathSegments.last;
    final sys = system;
    if (sys != null && !Platform.isWindows) {
      final id = await sys.enqueue(url, name, await _title(version));
      if (_url != url) {
        // Cancelled while Android was taking it.
        if (id != null) unawaited(sys.remove(id).catchError((_) {}));
        return null;
      }
      if (id != null) {
        unawaited(_remember(id, url, version));
        return _follow(id, url);
      }
    }
    final token = CancelToken();
    _cancel = token;
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$name');
      await Dio().download(url, file.path, cancelToken: token, onReceiveProgress: (got, total) {
        if (total > 0 && !token.isCancelled) progress.value = got / total;
      });
      if (token.isCancelled) return null;
      _cancel = null;
      _url = null;
      progress.value = null;
      if (Platform.isWindows) {
        await Process.start(file.path, const [], mode: ProcessStartMode.detached);
        exit(0);
      }
      _readyUrl = url;
      ready.value = file;
      return await _installWhenOpen();
    } catch (_) {
      if (token.isCancelled) return null;
      _cancel = null;
      _url = null;
      progress.value = null;
      _stoppedUrl = url;
      failed.value = true;
      return null;
    }
  }

  /// Shows again a system download that was still running when the app was
  /// last closed, and takes over one that finished meanwhile. Run once per
  /// cold start, before [clearOld].
  static Future<void> resumeIfRunning() async {
    final sys = system;
    if (sys == null || running) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getInt(_keyId);
      final url = prefs.getString(_keyUrl);
      if (id == null || url == null) return;
      if (running) return;
      _url = url;
      version = prefs.getString(_keyVersion);
      progress.value = 0;
      unawaited(_follow(id, url));
    } catch (_) {}
  }

  /// Watches system download [id] until it ends; resolves like [start].
  static Future<String?> _follow(int id, String url) {
    _systemId = id;
    final done = _done = Completer<String?>();
    _poll?.cancel();
    _poll = Timer.periodic(pollEvery, (_) => unawaited(_look(id, url)));
    unawaited(_look(id, url));
    return done.future;
  }

  static Future<void> _look(int id, String url) async {
    if (_looking || _systemId != id) return;
    _looking = true;
    try {
      final s = await system!.status(id);
      if (_systemId != id) return;
      if (s.going) {
        if (s.total > 0) progress.value = (s.got / s.total).clamp(0.0, 1.0);
        return;
      }
      final done = _done;
      _done = null;
      _stopFollowing();
      unawaited(_forget());
      _url = null;
      progress.value = null;
      final path = s.path;
      if (s.state == 'done' && path != null && File(path).existsSync()) {
        _readyUrl = url;
        ready.value = File(path);
        final answer = await _installWhenOpen();
        if (done != null && !done.isCompleted) done.complete(answer);
        return;
      }
      if (s.state != 'gone') {
        _stoppedUrl = url;
        failed.value = true;
        unawaited(system!.remove(id).catchError((_) {}));
      }
      if (done != null && !done.isCompleted) done.complete(null);
    } catch (_) {
      // The bridge did not answer this time; the next look tries again.
    } finally {
      _looking = false;
    }
  }

  static void _stopFollowing() {
    _poll?.cancel();
    _poll = null;
    _systemId = null;
    final done = _done;
    _done = null;
    if (done != null && !done.isCompleted) done.complete(null);
  }

  /// The notification's title: the app's name and the version.
  static Future<String> _title(String? version) async {
    var name = '';
    try {
      name = (await PackageInfo.fromPlatform()).appName;
    } catch (_) {}
    return [name, version].where((x) => x != null && x.isNotEmpty).join(' ');
  }

  static Future<void> _remember(int id, String url, String? version) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyId, id);
      await prefs.setString(_keyUrl, url);
      if (version == null) {
        await prefs.remove(_keyVersion);
      } else {
        await prefs.setString(_keyVersion, version);
      }
    } catch (_) {}
  }

  static Future<void> _forget() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyId);
      await prefs.remove(_keyUrl);
      await prefs.remove(_keyVersion);
    } catch (_) {}
  }

  /// Opens the installer now when the app is on screen; when the download
  /// finished in the background, Android would not let it open, so it opens
  /// when the person comes back, and the nav shows "Update ready · Install"
  /// meanwhile.
  static Future<String?> _installWhenOpen() async {
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.resumed) return install();
    _installOnResume = true;
    _watchResume();
    return null;
  }

  static void _watchResume() {
    _resume ??= _InstallResume();
    WidgetsBinding.instance.removeObserver(_resume!);
    WidgetsBinding.instance.addObserver(_resume!);
  }

  /// Hands the finished file to Android's installer. When Android first
  /// asks to allow installs from this app, the install tries once more by
  /// itself when the person comes back from that page.
  static Future<String?> install() async {
    final file = ready.value;
    if (file == null || NewVersionSheet.installApk == null) return null;
    final answer = await NewVersionSheet.installApk!(file);
    _waitingForPermission = answer == 'needs_permission';
    if (_waitingForPermission) _watchResume();
    return answer;
  }

  /// Back in the app: open the installer for a download that finished in
  /// the background, or try once more after the "allow installs" page.
  /// Never a loop.
  static Future<void> _backInApp() async {
    if (_installOnResume) {
      _installOnResume = false;
      if (!_waitingForPermission) WidgetsBinding.instance.removeObserver(_resume!);
      await install();
      return;
    }
    if (!_waitingForPermission) return;
    _waitingForPermission = false;
    WidgetsBinding.instance.removeObserver(_resume!);
    final file = ready.value;
    if (file == null || NewVersionSheet.installApk == null) return;
    final answer = await NewVersionSheet.installApk!(file);
    // Still not allowed: stay ready, so the nav's Install tries again.
    if (answer == 'needs_permission') _waitingForPermission = false;
  }

  /// Deletes update files left by earlier downloads (an installed or
  /// abandoned app-vX.apk / setup .exe) in the app's cache and, on Android,
  /// its Download/ folder, keeping only the one this session is holding for
  /// install and any that a running download is writing. Run once per cold
  /// start.
  static Future<void> clearOld({Directory? dir}) async {
    final dirs = <Directory>[];
    try {
      dirs.add(dir ?? await getTemporaryDirectory());
      if (dir == null && Platform.isAndroid && !running) {
        final ext = await getExternalStorageDirectory();
        if (ext != null) dirs.add(Directory('${ext.path}/Download'));
      }
    } catch (_) {}
    final keep = ready.value?.path;
    for (final d in dirs) {
      try {
        if (!d.existsSync()) continue;
        await for (final f in d.list()) {
          final name = f.uri.pathSegments.last;
          final update = name.endsWith('.apk') || (name.startsWith('sticks-windows-setup') && name.endsWith('.exe'));
          if (f is File && update && f.path != keep) await f.delete();
        }
      } catch (_) {}
    }
  }

  /// Forgets the kept file and any system download. Tests only.
  @visibleForTesting
  static void resetReady() {
    ready.value = null;
    _readyUrl = null;
    _waitingForPermission = false;
    _installOnResume = false;
    _stoppedUrl = null;
    _stopFollowing();
    _url = null;
    progress.value = null;
    failed.value = false;
    if (_resume != null) WidgetsBinding.instance.removeObserver(_resume!);
  }
}

class _InstallResume with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(NewVersionDownload._backInApp());
  }
}

class _NewVersionSheetState extends State<NewVersionSheet> {
  @override
  void initState() {
    super.initState();
    if (widget.progress != null) NewVersionDownload.progress.value = widget.progress;
    NewVersionDownload.progress.addListener(_changed);
    NewVersionDownload.failed.addListener(_changed);
    if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_start().catchError((Object e) => debugPrint('==> NewVersionSheet: could not start: $e')));
      });
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    // Closing the sheet keeps the download going.
    NewVersionDownload.progress.removeListener(_changed);
    NewVersionDownload.failed.removeListener(_changed);
    super.dispose();
  }

  bool get _canDownload =>
      (Platform.isWindows && widget.update.url.endsWith('.exe')) ||
      (Platform.isAndroid && widget.update.url.endsWith('.apk') && NewVersionSheet.installApk != null);

  Future<void> _start() async {
    final url = widget.update.url;
    if (!_canDownload) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final answer = await NewVersionDownload.start(url, version: widget.update.version);
    // "needs_permission": Android's "allow installs" page is open; Update
    // tries again after.
    if (answer == 'started' && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppHelpers.getTranslation;
    final l = AppSheetLook.of(context);
    final p = NewVersionDownload.progress.value;
    final u = widget.update;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            key: const ValueKey('new_version_sheet'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSheetHead(
                icon: RemixIcons.download_2_line,
                tag: t(TrKeys.newVersionAvailable),
                title: '${t(TrKeys.whatsNewIn)} ${u.version}',
                sub: '${t(TrKeys.youHaveVersion)} ${u.current}',
              ),
              if (u.notes.isNotEmpty)
                Flexible(
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
                    child: SingleChildScrollView(child: NoteText(u.notes)),
                  ),
                ),
              const SizedBox(height: 16),
              if (p != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    key: const ValueKey('new_version_progress'),
                    value: p,
                    minHeight: 8,
                    backgroundColor: l.rule,
                    valueColor: AlwaysStoppedAnimation(l.ink),
                  ),
                ),
                const SizedBox(height: 8),
                Text('${t(TrKeys.downloading)} ${(p * 100).round()}%', style: l.body(13, l.soft)),
                const SizedBox(height: 12),
                AppSheetButton(t(TrKeys.cancel), kind: AppSheetButtonKind.outline, onTap: () {
                  NewVersionDownload.cancel();
                  Navigator.of(context).pop();
                }),
              ] else ...[
                if (NewVersionDownload.failed.value) ...[
                  Text(t(TrKeys.downloadFailed), style: l.body(13, l.alert)),
                  const SizedBox(height: 8),
                ],
                AppSheetButton(t(TrKeys.updateNow), key: const ValueKey('new_version_update'), icon: RemixIcons.download_2_line, onTap: _start),
                const SizedBox(height: 8),
                AppSheetButton(t(TrKeys.later), kind: AppSheetButtonKind.outline, onTap: () => Navigator.of(context).pop()),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Runs [NewVersionSheet.maybeShow] again when the app returns to the
/// foreground, at most once per [NewVersionSheet.resumeEvery].
class _ResumeCheck with WidgetsBindingObserver {
  _ResumeCheck._(this.context);
  static _ResumeCheck? _one;
  BuildContext context;

  static void watch(BuildContext context) {
    if (_one != null) {
      _one!.context = context;
      return;
    }
    _one = _ResumeCheck._(context);
    WidgetsBinding.instance.addObserver(_one!);
  }

  static void stop() {
    if (_one != null) WidgetsBinding.instance.removeObserver(_one!);
    _one = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !context.mounted) return;
    unawaited(_resumed());
  }

  /// A tap on the update notification always checks, so the download
  /// starts; any other return waits for [NewVersionSheet.resumeEvery].
  Future<void> _resumed() async {
    final tapped = await NewVersionWatch.takeOpened();
    if (!context.mounted) return;
    final last = NewVersionSheet._lastCheck;
    if (!tapped && last != null && DateTime.now().difference(last) < NewVersionSheet.resumeEvery) return;
    unawaited(NewVersionSheet.maybeShow(context, startNow: tapped));
  }
}
