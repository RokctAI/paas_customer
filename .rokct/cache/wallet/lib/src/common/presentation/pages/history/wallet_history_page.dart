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

// Ported from commerce marketplace_sdk's WalletHistoryPage as part of
// re-homing the wallet card into wallet_sdk (the transaction list behind
// the card's history arrow, now this SDK's /wallet-history route). The
// donor already read only base_sdk symbols (profileProvider's
// getWallet/getWalletPage drive the list). Port deltas, on purpose:
//   * The app bar's Top-up button opens this SDK's WalletTopUpPage as a
//     modal sheet (the finished port of the marketplace top-up sheet), the
//     same shape as Send.
//   * The Send button opens this SDK's ported WalletSendScreen.
//   * The Loan button shows only when lending is enabled
//     (AppHelpers.getLendingEnabled()) AND the app provides a loan screen
//     (EmbeddedWidgets.I.loanScreen() is declared, polaris today). An app
//     without one, supacharge for example, shows no Loan button at all.
//   * Each row opens a detail sheet (WalletRowDetailSheet). An SDK that
//     knows more about a row - lms_sdk's billing record for a
//     subscription payment (Ray, 2026-10-17, C8: billing history becomes
//     the detail view of the wallet row) - adds it through the static
//     [WalletHistoryPage.rowDetailBuilder] seam, set from its di_hook.
//   * Saved cards show above the list, each with a remove button
//     (SavedCardsSection).
//   * statementOnly hides Top-up, Send and the saved cards, for an app
//     whose wallet holds no money and only shows lines like a statement
//     (Polaris, Ray 2026-12-20: "The wallet was just for clients to see
//     like a statement"; saved cards, Ray 2026-12-21: "Clients in Polaris
//     don't but those in delivery platform do"; queue items 222, 289).
//     Default off, so other apps keep all three.
//   * No @RoutePage annotation here — the host-side shell in the installed
//     wallet_route_pages.dart carries it (this SDK's convention, same as
//     WalletTopUpPage).

import 'package:base_sdk/src/navigation/embedded_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:base_sdk/src/application/profile/profile_notifier.dart';
import 'package:base_sdk/src/application/profile/profile_provider.dart';
import 'package:base_sdk/src/application/profile/profile_state.dart';
import 'package:base_sdk/src/models/response/wallet_histories_response.dart';
import 'package:base_sdk/src/services/app_helpers.dart';
import 'package:base_sdk/src/services/local_storage.dart';
import 'package:base_sdk/src/services/tr_keys.dart';
import 'package:base_sdk/src/presentation/components/app_bars/common_app_bar.dart';
import 'package:base_sdk/src/presentation/components/badges.dart';
import 'package:intl/intl.dart' as intl;
import 'package:base_sdk/src/presentation/components/floating_nav/floating_bottom_nav.dart';
import 'package:remixicon/remixicon.dart';
import 'package:base_sdk/src/presentation/components/buttons/second_button.dart';
import 'package:base_sdk/src/presentation/components/loading.dart';
import 'package:base_sdk/src/presentation/theme/app_style.dart';

import 'package:wallet_sdk/src/common/presentation/pages/cards/saved_cards_section.dart';
import 'package:wallet_sdk/src/common/presentation/pages/history/wallet_row_detail_sheet.dart';
import 'package:wallet_sdk/src/common/presentation/pages/send/wallet_send_screen.dart';
import 'package:wallet_sdk/src/common/presentation/pages/topup/wallet_topup_page.dart';
import 'package:base_sdk/src/presentation/components/app_sheet.dart';

// Capitalize helper carried over from the donor.
extension StringExtension on String {
  String capitalize() {
    return isNotEmpty ? '${this[0].toUpperCase()}${substring(1)}' : '';
  }
}

class WalletHistoryPage extends ConsumerStatefulWidget {
  final bool isBackButton;

  /// A statement-only wallet: no Top-up or Send buttons and no saved cards,
  /// because the wallet holds no money of its own and only lists lines
  /// (Polaris: loans are paid out and repaid through the lender's bank, never
  /// by saved card). Off by default.
  final bool statementOnly;

  const WalletHistoryPage({
    super.key,
    this.isBackButton = true,
    this.statementOnly = false,
  });

  /// Extra detail for a tapped wallet row, shown in its detail sheet under
  /// the row's own facts. Set by a home SDK's di_hook (lms_sdk shows the
  /// billing record behind a subscription payment); answers null for rows
  /// it knows nothing about. Null (the default) shows the row facts only.
  static Widget? Function(BuildContext context, WalletData row)?
      rowDetailBuilder;

  @override
  ConsumerState<WalletHistoryPage> createState() => _WalletHistoryState();
}

class _WalletHistoryState extends ConsumerState<WalletHistoryPage> {
  late RefreshController controller;
  late ProfileState state;
  late ProfileNotifier event;
  final bool isLtr = LocalStorage.getLangLtr();

  /// Whether this app provides a loan screen. Only apps that compose one
  /// (polaris today; the marketplace or merchants could declare it too)
  /// show the Loan button; elsewhere, supacharge for one, it would do
  /// nothing (Ray, 2026-10-13: "this button is not needed in supacharge").
  late final bool _hasLoanScreen = _loanScreenAvailable();

  static bool _loanScreenAvailable() {
    try {
      EmbeddedWidgets.I.loanScreen();
      return true;
    } on StateError {
      return false;
    }
  }

  @override
  void initState() {
    controller = RefreshController();
    // A demo session fetches too: base_sdk's DemoGatewayInterceptor answers
    // api.user.get_wallet_history from wallet_sdk's demo fixture.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(profileProvider.notifier).getWallet(context);
    });
    super.initState();
  }

  @override
  void didChangeDependencies() {
    event = ref.read(profileProvider.notifier);
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // A modal sheet, the same shape as Send (Ray, 2026-09-23).
  void _openTopUp() => WalletTopUpPage.showAsSheet(context);

  void _openSendSheet() {
    showAppSheet(context, (_) => ProviderScope(
        child: Consumer(
          builder: (context, ref, _) => const WalletSendScreen(),
        ),
      ), scroll: false);
  }

  void _openLoanSheet() {
    // Guarded: the loan screen is host plumbing reached through
    // EmbeddedWidgets; a shell composed without it logs and stays put.
    final Widget loan;
    try {
      loan = EmbeddedWidgets.I.loanScreen();
    } catch (e) {
      debugPrint('==> loan screen unavailable: $e');
      return;
    }
    showAppSheet(context, (_) => ProviderScope(child: loan), scroll: false);
  }

  @override
  Widget build(BuildContext context) {
    state = ref.watch(profileProvider);
    final List<WalletData> history =
        state.walletHistory ?? const <WalletData>[];
    final bool showLoading = state.isLoadingHistory;
    return Directionality(
      textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppStyle.surfaceDark,
        body: Stack(
          children: [
            Column(
              children: [
                CommonAppBar(
                  child: Column(
                    children: [
                      // Flexible, not a fixed spacer: CommonAppBar's box is
                      // 76.h plus the status-bar inset less 20.h of bottom
                      // padding, so a rigid 55.h here leaves the row only
                      // (1.h + inset) of room. Wherever ScreenUtil scales
                      // 1:1 (any window >= 600 dp wide - the tour's tablet
                      // leg) that is 25 dp for a 35 dp row: the 10 px
                      // BOTTOM OVERFLOWED stripe. Flexible keeps the full
                      // 55.h wherever it fits (phones are pixel-identical)
                      // and yields only the shortfall elsewhere.
                      Flexible(child: 55.verticalSpace),
                      Row(
                        children: [
                          10.horizontalSpace,
                          // Gives way first, so a long word or a large text
                          // size never pushes the buttons off the screen.
                          Flexible(
                            child: Text(
                              AppHelpers.getTranslation(TrKeys.transactions),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppStyle.interNoSemi(
                                size: 18,
                                color: AppStyle.textPrimary,
                              ),
                            ),
                          ),
                          if (!widget.statementOnly) ...[
                            5.horizontalSpace,
                            SecondButton(
                              title: AppHelpers.getTranslation(TrKeys.topup),
                              bgColor: AppStyle.primary,
                              titleColor: AppStyle.white,
                              titleSize: 12.sp,
                              onTap: _openTopUp,
                            ),
                            5.horizontalSpace,
                            SecondButton(
                              title: AppHelpers.getTranslation(TrKeys.send),
                              bgColor: AppStyle.primary,
                              titleColor: AppStyle.white,
                              titleSize: 12.sp,
                              onTap: _openSendSheet,
                            ),
                          ],
                          if (_hasLoanScreen &&
                              AppHelpers.getLendingEnabled()) ...[
                            5.horizontalSpace,
                            SecondButton(
                              title: AppHelpers.getTranslation(TrKeys.loan),
                              bgColor: AppStyle.primary,
                              titleColor: AppStyle.white,
                              titleSize: 12.sp,
                              onTap: _openLoanSheet,
                            ),
                          ],
                          5.horizontalSpace,
                        ],
                      ),
                    ],
                  ),
                ),
                if (!widget.statementOnly) const SavedCardsSection(),
                Expanded(
                  child: showLoading
                      ? const Center(child: Loading())
                      : state.isEmptyWallet || history.isEmpty
                          ? _resultEmpty()
                          : SmartRefresher(
                              enablePullDown: true,
                              enablePullUp: true,
                              physics: const BouncingScrollPhysics(),
                              controller: controller,
                              onLoading: () =>
                                  event.getWalletPage(context, controller),
                              onRefresh: () => event.getWallet(context,
                                  refreshController: controller),
                              child: ListView.builder(
                                padding: EdgeInsets.all(16.r),
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                scrollDirection: Axis.vertical,
                                itemCount: history.length,
                                itemBuilder: (context, index) => GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => WalletRowDetailSheet.show(
                                    context,
                                    history[index],
                                    WalletHistoryPage.rowDetailBuilder,
                                  ),
                                  child: Container(
                                  margin: EdgeInsets.only(bottom: 16.h),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12.r),
                                    color:
                                        history[index].type == "topup"
                                            ? Colors.green.withValues(alpha: 0.5)
                                            : history[index].type ==
                                                    "withdraw"
                                                ? AppStyle.red.withValues(alpha: 0.5)
                                                : AppStyle.cardDark,
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(
                                          top: 16.r,
                                          right: 16.r,
                                          left: 16.r,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "${AppHelpers.getTranslation(TrKeys.paymentDate)}: ${intl.DateFormat("MMM dd,yyyy h:mm a").format(DateTime.tryParse(history[index].createdAt ?? "")?.toLocal() ?? DateTime.now())}",
                                              style: AppStyle.interRegular(
                                                size: 12.sp,
                                                color: AppStyle.textPrimary,
                                              ),
                                            ),
                                            4.verticalSpace,
                                            RichText(
                                              text: TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text: "Ref: ",
                                                    style: AppStyle.interBold(
                                                      size: 16.sp,
                                                      color: AppStyle.textPrimary,
                                                    ),
                                                  ),
                                                  TextSpan(
                                                    text: history[index]
                                                            .note ??
                                                        "",
                                                    style: AppStyle.interRegular(
                                                      size: 16.sp,
                                                      color: AppStyle.textPrimary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Divider(color: AppStyle.strokeDark),
                                      Padding(
                                        padding: EdgeInsets.only(
                                          bottom: 16.r,
                                          right: 16.r,
                                          left: 16.r,
                                        ),
                                        child: Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  "Transaction type: ",
                                                  style: AppStyle.interRegular(
                                                    size: 12.sp,
                                                    color: AppStyle.textPrimary,
                                                  ),
                                                ),
                                                Text(
                                                  AppHelpers.numberFormat(
                                                    number: history[index]
                                                        .price,
                                                  ),
                                                  style: AppStyle.interBold(
                                                    size: 16.sp,
                                                    color: AppStyle.textPrimary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  (history[index]
                                                              .type ??
                                                          "")
                                                      .capitalize(),
                                                  style: AppStyle.interBold(
                                                    size: 12.sp,
                                                    color: AppStyle.textPrimary,
                                                  ),
                                                ),
                                                Text(
                                                  'Status: ${(history[index].status ?? "").capitalize()}',
                                                  style: AppStyle.interRegular(
                                                    size: 12.sp,
                                                    color: AppStyle.textPrimary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ),
                              ),
                            ),
                ),
              ],
            ),
            // The floating nav's back-only pill (FloatingNavBack, core#125 — design
            // strip section 12's one-back rule): the shared pill housing carrying
            // only the leading back segment, this screen's ONE back affordance,
            // replacing the standalone PopButton. Back-only (empty tab list)
            // because the host app's root tabs are not reachable from this SDK
            // package's pushed route. Embedded hosts that pass isBackButton: false
            // still render no back at all.
            if (widget.isBackButton)
              Positioned.fill(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: FloatingBottomNav(
                    mode: FloatingNavTabsMode(
                      tabs: const [],
                      currentIndex: 0,
                      onSelect: (_) {},
                      back: FloatingNavBack(
                        icon: Remix.arrow_left_wide_fill,
                        label: AppHelpers.getTranslation(TrKeys.back),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _resultEmpty() {
    return EmptyBadge(
      subtitleText: "Your Transaction History will appear here",
      titleText: "No Transactions",
    );
  }
}
