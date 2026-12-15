import 'package:by3ly/features/compare/data/models/compare_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CompareModel parsing (shapes from the real API)', () {
    test('a bare data list of products is parsed and normalised', () {
      final model = CompareModel.fromJson({
        'status': true,
        'message': 'ok',
        'data': [
          {
            'id': '11',
            'name': 'Rocky Top',
            'description': 'Description here',
            'price': '1500',
            'final_price': '1200',
            'old_price': 1500.0,
            'currency': 'EGP',
            'image': 'main.jpg',
            'rate': 5,
            'reviews_count': 4,
            'views': 42,
            'countCommenets': '3',
            'listing_type': 'sale',
            'listing_type_label': 'بيع',
            'furnishing_label': '  ',
            'furnishing': 'furnished',
            'location': 'Nasr City',
            'is_urgent': 1,
            'is_negotiable': false,
            'isFavourite': 'true',
            'status': 3,
            'created_at': '2026-01-01',
          },
          {
            'id': 22,
            'name': 'Rocky Top #2',
            'desc': 'desc2',
            'price': '   ',
            'seller': {'id': 77, 'name': 'Seller X', 'rating': '5'},
          },
        ],
      });

      expect(model.isSuccess, isTrue);
      expect(model.products, hasLength(2));

      final p = model.products[0];
      expect(p.id, 11);
      expect(p.description, 'Description here');
      expect(p.price, '1500');
      expect(p.finalPrice, 1200);
      expect(p.oldPrice, '1500');
      expect(p.rate, '5');
      expect(p.commentsCount, 3);
      expect(p.type, 'بيع');
      expect(p.furnishing, 'furnished');
      expect(p.isUrgent, isTrue);
      expect(p.isNegotiable, isFalse);
      expect(p.isFavourite, isTrue);
      expect(p.status, 3);
      expect(p.date, '2026-01-01');

      final p2 = model.products[1];
      expect(p2.description, 'desc2');
      expect(p2.price, isNull);
      expect(p2.isFavourite, isFalse);
      expect(p2.seller?.name, 'Seller X');
      expect(p2.seller?.rating, 5);
    });

    test('data map with a products key parses', () {
      final model = CompareModel.fromJson({
        'status': 1,
        'data': {
          'products': [
            {'id': 1, 'name': 'P1'},
            {'id': 2, 'name': 'P2'},
          ],
        },
      });
      expect(model.isSuccess, isTrue);
      expect(model.products.map((p) => p.id), [1, 2]);
    });

    test('nested data.data.products parses', () {
      final model = CompareModel.fromJson({
        'status': true,
        'data': {
          'data': {
            'products': [
              {'id': 5},
            ],
          },
        },
      });
      expect(model.products.single.id, 5);
    });

    test('status 0 is not a success', () {
      final model = CompareModel.fromJson({'status': 0, 'data': null});
      expect(model.isSuccess, isFalse);
      expect(model.products, isEmpty);
    });

    test('missing data gives no products', () {
      expect(CompareModel.fromJson({'status': true}).products, isEmpty);
    });
  });
}
