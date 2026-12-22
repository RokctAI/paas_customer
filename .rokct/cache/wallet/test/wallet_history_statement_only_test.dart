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

// The wallet history page shows Top-up, Send and the saved cards by default
// (delivery platforms), and hides all three when the app's wallet is only a
// statement (Polaris, queue items 222 and 289).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:base_sdk/src/presentation/components/buttons/second_button.dart';
import 'package:wallet_sdk/src/common/infrastructure/repositories/card_billing_api.dart';
import 'package:wallet_sdk/src/common/presentation/pages/cards/saved_cards_section.dart';
import 'package:wallet_sdk/wallet_sdk.dart';

class _OneCardApi extends CardBillingApi {
  const _OneCardApi();

  @override
  Future<List<WalletSavedCard>> savedCards() async => const [
        WalletSavedCard(
          id: 'CARD-1',
          lastFour: '4242',
          cardType: 'Visa',
          expiryDate: '12/30',
          isDefault: true,
          renewsAutomatically: true,
        ),
      ];
}

// A phone. The test default (800x600) is a wide, low window that no phone has.
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(home: child),
    ),
  );
}

void main() {
  testWidgets('the default page offers Top-up and Send', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      _host(const WalletHistoryPage(isBackButton: false)),
    );
    await tester.pump();

    // No loan screen is declared here, so no Loan button: just the pair.
    expect(find.byType(SecondButton), findsNWidgets(2));
  });

  testWidgets('a statement-only page offers neither Top-up nor Send',
      (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      _host(const WalletHistoryPage(isBackButton: false, statementOnly: true)),
    );
    await tester.pump();

    expect(find.byType(SecondButton), findsNothing);
  });

  testWidgets('the default page keeps the saved cards', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      _host(const WalletHistoryPage(isBackButton: false)),
    );
    await tester.pump();

    expect(find.byType(SavedCardsSection), findsOneWidget);
  });

  testWidgets('a statement-only page has no saved cards', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      _host(const WalletHistoryPage(isBackButton: false, statementOnly: true)),
    );
    await tester.pump();

    expect(find.byType(SavedCardsSection), findsNothing);
  });

  testWidgets('the saved cards section draws a row for a saved card',
      (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      _host(const Scaffold(body: SavedCardsSection(api: _OneCardApi()))),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('saved-card-CARD-1')), findsOneWidget);
  });

  test('statementOnly is off unless an app asks for it', () {
    expect(const WalletHistoryPage().statementOnly, isFalse);
    expect(const WalletHistoryPage(statementOnly: true).statementOnly, isTrue);
  });
}
