import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:new_block/features/weapons/data/datasources/weapons_local_data_source_impl.dart';
import 'package:new_block/features/weapons/data/models/weapon_model.dart';
import 'package:new_block/features/weapons/domain/entities/weapon.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences sharedPreferences;
  late WeaponsLocalDataSourceImpl dataSource;

  const tWeapon = WeaponModel(
    id: 'weapon-001',
    name: 'Vandal',
    category: 'Rifles',
    imageUrl: 'https://example.com/vandal.png',
    skins: [
      WeaponSkin(
        name: 'Prime Vandal',
        displayIcon: 'https://example.com/prime.png',
        videoUrl: 'https://example.com/prime-video.mp4',
      ),
      WeaponSkin(
        name: 'Reaver Vandal',
        displayIcon: 'https://example.com/reaver.png',
      ),
    ],
    stats: WeaponStats(
      fireRate: 9.75,
      magazineSize: 25,
      reloadTimeSeconds: 2.5,
      equipTimeSeconds: 0.75,
      runSpeedMultiplier: 0.8,
    ),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    sharedPreferences = await SharedPreferences.getInstance();

    dataSource = WeaponsLocalDataSourceImpl(
      sharedPreferences: sharedPreferences,
    );
  });

  group('WeaponsLocalDataSourceImpl', () {
    test('should cache and retrieve complete weapon data', () async {
      // Arrange & Act
      await dataSource.cacheWeapons([tWeapon]);

      final result = await dataSource.getLastWeapons();

      // Assert
      expect(result, hasLength(1));

      final cachedWeapon = result.first;

      expect(cachedWeapon.id, tWeapon.id);
      expect(cachedWeapon.name, tWeapon.name);
      expect(cachedWeapon.category, tWeapon.category);
      expect(cachedWeapon.imageUrl, tWeapon.imageUrl);

      expect(cachedWeapon.skins, hasLength(2));

      expect(cachedWeapon.skins[0].name, 'Prime Vandal');
      expect(
        cachedWeapon.skins[0].displayIcon,
        'https://example.com/prime.png',
      );
      expect(
        cachedWeapon.skins[0].videoUrl,
        'https://example.com/prime-video.mp4',
      );

      expect(cachedWeapon.skins[1].name, 'Reaver Vandal');
      expect(cachedWeapon.skins[1].videoUrl, isNull);

      expect(cachedWeapon.stats, isNotNull);
      expect(cachedWeapon.stats!.fireRate, 9.75);
      expect(cachedWeapon.stats!.magazineSize, 25);
      expect(cachedWeapon.stats!.reloadTimeSeconds, 2.5);
      expect(cachedWeapon.stats!.equipTimeSeconds, 0.75);
      expect(cachedWeapon.stats!.runSpeedMultiplier, 0.8);

      expect(cachedWeapon.toJson(), equals(tWeapon.toJson()));
    });

    test('should throw an exception when no cached data exists', () async {
      // Act & Assert
      expect(() => dataSource.getLastWeapons(), throwsA(isA<Exception>()));
    });
  });
}
