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

import 'dart:io' show exit;

import 'package:flutter/foundation.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

/// The Windows tray icon, for any app that wants one. Off until the app
/// calls [start]: closing the window then hides the app to the tray instead
/// of quitting, so work it does while minimized keeps running. The tray menu
/// has Open and Quit, and a click on the icon opens the window.
///
/// The app brings its own look: the icon (a bundled .ico asset path, such as
/// `packages/<sdk>/lib/assets/tray/<app>.ico`), the tooltip and the two menu
/// words, already in the person's language.
///
/// Windows only, fail-open: on any other platform [start] does nothing, and
/// if the tray cannot start the window closes normally.
class DesktopTray with TrayListener, WindowListener {
  DesktopTray._();

  static final DesktopTray instance = DesktopTray._();

  static const String openKey = 'open';
  static const String quitKey = 'quit';

  bool _started = false;

  /// Whether this platform gets a tray icon.
  static bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

  /// Whether the tray is up (only after a [start] that worked).
  bool get started => _started;

  /// Puts the icon in the tray and makes closing the window hide it.
  /// Safe to call more than once; only the first working call counts.
  Future<void> start({
    required String icon,
    required String tooltip,
    required String openLabel,
    required String quitLabel,
  }) async {
    if (!supported || _started) return;
    try {
      await windowManager.ensureInitialized();
      await trayManager.setIcon(icon);
      await trayManager.setToolTip(tooltip);
      await trayManager.setContextMenu(Menu(items: [
        MenuItem(key: openKey, label: openLabel),
        MenuItem.separator(),
        MenuItem(key: quitKey, label: quitLabel),
      ]));
      trayManager.addListener(this);
      windowManager.addListener(this);
      // Only after the icon is up: a failed tray must not trap the window.
      await windowManager.setPreventClose(true);
      _started = true;
    } catch (e) {
      debugPrint('Desktop tray skipped: $e');
    }
  }

  Future<void> _open() async {
    await windowManager.show();
    await windowManager.focus();
  }

  Future<void> _quit() async {
    try {
      await trayManager.destroy();
      await windowManager.setPreventClose(false);
      await windowManager.destroy();
    } finally {
      exit(0);
    }
  }

  @override
  void onWindowClose() {
    // Close hides to the tray; Quit in the tray menu really ends the app.
    windowManager.hide();
  }

  @override
  void onTrayIconMouseDown() => _open();

  @override
  void onTrayIconRightMouseDown() => trayManager.popUpContextMenu();

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    if (menuItem.key == openKey) _open();
    if (menuItem.key == quitKey) _quit();
  }
}
