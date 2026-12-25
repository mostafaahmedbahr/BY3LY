import 'package:by3ly/core/shared_widgets/product_cards.dart';
import 'package:by3ly/core/utils/sale_price.dart';
import 'package:by3ly/features/allSubCategoriesProducts/data/models/all_sub_categories_products_model.dart';
import 'package:by3ly/features/compare/data/models/compare_model.dart';
import 'package:by3ly/features/compare/presentation/views/compare_widgets/compare_spec_rows.dart';
import 'package:by3ly/features/fav/data/models/fav_model.dart';
import 'package:by3ly/features/productDetails/presentation/views/product_details_widgets/product_price_row.dart';
import 'package:by3ly/features/seeAllBestView/data/models/see_all_best_view_model.dart'
    as best;
import 'package:by3ly/lang/ar_lang.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/core_test_harness.dart';

Future<void> _pump(WidgetTester tester, Widget child) =>
    pumpCoreWidget(tester, Center(child: child));

void _expectStruck(WidgetTester tester, String price) => expect(
  tester.widget<Text>(find.text(price)).style?.decoration,
  TextDecoration.lineThrough,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('salePriceOf', () {
    test('formats the server final price like the price', () {
      expect(salePriceOf('14,000.00', 13800, 200), '13,800.00');
      expect(salePriceOf('1,385,000.00', 1384999.5, 1), '1,384,999.50');
      expect(salePriceOf('570.00', 540, 30), '540.00');
    });

    test('falls back to price - discount', () {
      expect(salePriceOf('1,550.00', null, 70), '1,480.00');
    });

    test('is null when there is no discount to show', () {
      expect(salePriceOf('600.00', 600, 0), isNull);
      expect(salePriceOf('99.50', 99.5, 0), isNull);
      expect(salePriceOf('600.00', null, null), isNull);
      expect(salePriceOf('600.00', -100, 700), isNull);
      expect(salePriceOf(null, 540, 30), isNull);
    });
  });

  test('discountLabelOf gives the amount and the percentage', () {
    expect(discountLabelOf('2,000.00', '1,800.00'), '200 (10%)');
    expect(
      discountLabelOf('2,000.00', '1,800.00', currency: 'EGP'),
      '200 EGP (10%)',
    );
    expect(discountLabelOf('100.00', '89.50'), '10.50 (11%)');
    expect(discountLabelOf('1,550.00', '1,549.00'), '1');
    expect(discountLabelOf('600.00', null), isNull);
  });

  test('models that ignored the discount now read it', () {
    final json = {'price': '570.00', 'discount': '30', 'final_price': 540};
    final fav = Favourites.fromJson(json);
    final sub = SubCategoryProduct.fromJson(json);
    final top = best.Products.fromJson(json);
    expect((fav.discount, fav.finalPrice), (30, 540));
    expect((sub.discount, sub.finalPrice), (30, 540));
    expect((top.discount, top.finalPrice), (30, 540));
  });

  testWidgets('a grid cell shows both prices without overflowing', (
    tester,
  ) async {
    await _pump(
      tester,
      SizedBox(
        width: 165,
        height: 235,
        child: ProductGridCard(
          imageUrl: '',
          title: 'A long product title that takes two whole lines',
          location: 'Cairo',
          price: '385,000.00',
          salePrice: '380,000.00',
          rating: '4.5',
          date: '2026-01-01',
          views: 12,
          onTap: () {},
        ),
      ),
    );
    expect(find.text('380,000.00'), findsOneWidget);
    expect(find.text('-5,000 (1%)'), findsOneWidget);
    _expectStruck(tester, '385,000.00');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a row card shows both prices, or only one without a discount', (
    tester,
  ) async {
    Widget card(String? sale) => ProductRowCard(
      imageUrl: '',
      title: 'Phone',
      price: '570.00',
      salePrice: sale,
      onTap: () {},
    );
    await _pump(tester, card('540.00'));
    expect(find.text('540.00'), findsOneWidget);
    expect(find.text('-30 (5%)'), findsOneWidget);
    _expectStruck(tester, '570.00');

    await _pump(tester, card(null));
    expect(find.text('540.00'), findsNothing);
    expect(
      tester.widget<Text>(find.text('570.00')).style?.decoration,
      isNot(TextDecoration.lineThrough),
    );
  });

  testWidgets('the details price row shows both prices', (tester) async {
    await _pump(
      tester,
      const ProductPriceRow(
        price: '14,000.00',
        salePrice: '13,800.00',
        currency: 'EGP',
      ),
    );
    expect(find.text('13,800.00'), findsOneWidget);
    expect(find.text('-200 (1%)'), findsOneWidget);
    expect(find.text('EGP'), findsOneWidget);
    _expectStruck(tester, '14,000.00');
  });

  testWidgets('compare shows the discount as an amount', (tester) async {
    late BuildContext context;
    await _pump(
      tester,
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    final products = [
      CompareProduct.fromJson({
        'price': '14,000.00',
        'discount': 200,
        'final_price': 13800,
        'currency': 'EGP',
      }),
      CompareProduct.fromJson({
        'price': '600.00',
        'discount': 0,
        'final_price': 600,
        'currency': 'EGP',
      }),
    ];
    final rows = {
      for (final row in buildSpecRows(context, products)) row.label: row.values,
    };
    expect(rows[ArLang.ar[LocaleKeys.discountLabel]], [
      '\u2066200 EGP (1%)\u2069',
      '-',
    ]);
    expect(rows[ArLang.ar[LocaleKeys.finalPriceLabel]], ['13,800.00 EGP', '-']);
  });
}
