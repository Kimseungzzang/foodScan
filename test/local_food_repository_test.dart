import 'package:flutter_test/flutter_test.dart';

import 'package:foodscan/models/food_scan_result.dart';
import 'package:foodscan/repositories/local_food_repository.dart';

void main() {
  late LocalFoodRepository repository;

  setUp(() {
    repository = LocalFoodRepository(
      assetLoader: (String key) async {
        if (key.contains('food_map')) {
          return '{"freshFoods":[{"name":"사과","calories":52,"keywords":["apple","사과"]}]}';
        }
        return '{"packagedFoods":[{"barcode":"8899110000015","name":"테스트바","calories":100,"keywords":["test bar"]}]}';
      },
    );
  });

  test('findByBarcode returns packaged item', () async {
    final item = await repository.findByBarcode('8899110000015');
    expect(item, isNotNull);
    expect(item?.name, '테스트바');
  });

  test('findBestByText prefers packaged for packaged mode', () async {
    final item = await repository.findBestByText(
      'this is test bar nutrition info',
      preferredMode: ScanMode.packaged,
    );
    expect(item, isNotNull);
    expect(item?.name, '테스트바');
  });

  test('findBestByLabels returns fresh item', () async {
    final item = await repository.findBestByLabels(<String>['apple', 'fruit']);
    expect(item, isNotNull);
    expect(item?.name, '사과');
  });

  test('throws when packaged barcode is invalid format', () async {
    final invalidRepo = LocalFoodRepository(
      assetLoader: (String key) async {
        if (key.contains('food_map')) {
          return '{"freshFoods":[]}';
        }
        return '{"packagedFoods":[{"barcode":"1234567890123","name":"잘못된바코드","calories":100,"keywords":["bad"]}]}';
      },
    );

    expect(
      () => invalidRepo.ensureLoaded(),
      throwsA(isA<FormatException>()),
    );
  });

  test('throws when packaged barcode is duplicated', () async {
    final dupRepo = LocalFoodRepository(
      assetLoader: (String key) async {
        if (key.contains('food_map')) {
          return '{"freshFoods":[]}';
        }
        return '{"packagedFoods":[{"barcode":"8899110000015","name":"A","calories":100,"keywords":["a"]},{"barcode":"8899110000015","name":"B","calories":200,"keywords":["b"]}]}';
      },
    );

    expect(
      () => dupRepo.ensureLoaded(),
      throwsA(isA<FormatException>()),
    );
  });
}
