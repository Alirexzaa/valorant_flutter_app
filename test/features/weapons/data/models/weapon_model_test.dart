import 'package:flutter_test/flutter_test.dart';
import 'package:new_block/features/weapons/data/models/weapon_model.dart';
import 'package:new_block/features/weapons/domain/entities/weapon.dart';

void main() {
  const tWeapon = WeaponModel(
    id: 'weapon-1',
    name: 'Vandal',
    category: 'Rifles',
    imageUrl: 'vandal-icon-url',
    skins: [
      WeaponSkin(
        name: 'Prime Vandal',
        displayIcon: 'prime-icon-url',
        videoUrl: 'prime-video-url',
      ),
      WeaponSkin(name: 'Reaver Vandal', displayIcon: 'reaver-icon-url'),
    ],
    stats: WeaponStats(
      fireRate: 9.75,
      magazineSize: 25,
      reloadTimeSeconds: 2.5,
      equipTimeSeconds: 0.75,
      runSpeedMultiplier: 0.8,
    ),
  );

  group('WeaponModel Serialization', () {
    test('should preserve all fields through a JSON round trip', () {
      // Arrange
      final json = tWeapon.toJson();

      // Act
      final result = WeaponModel.fromJson(json);

      // Assert
      expect(result.id, tWeapon.id);
      expect(result.name, tWeapon.name);
      expect(result.category, tWeapon.category);
      expect(result.imageUrl, tWeapon.imageUrl);

      expect(result.skins.length, 2);

      expect(result.skins[0].name, 'Prime Vandal');
      expect(result.skins[0].displayIcon, 'prime-icon-url');
      expect(result.skins[0].videoUrl, 'prime-video-url');

      expect(result.skins[1].name, 'Reaver Vandal');
      expect(result.skins[1].displayIcon, 'reaver-icon-url');
      expect(result.skins[1].videoUrl, isNull);

      expect(result.stats, isNotNull);
      expect(result.stats!.fireRate, 9.75);
      expect(result.stats!.magazineSize, 25);
      expect(result.stats!.reloadTimeSeconds, 2.5);
      expect(result.stats!.equipTimeSeconds, 0.75);
      expect(result.stats!.runSpeedMultiplier, 0.8);
    });

    test('should serialize all weapon fields into JSON', () {
      // Act
      final json = tWeapon.toJson();

      // Assert
      expect(json['uuid'], 'weapon-1');
      expect(json['displayName'], 'Vandal');
      expect(json['category'], 'Rifles');
      expect(json['displayIcon'], 'vandal-icon-url');

      expect(json['skins'], isA<List>());
      expect(json['skins'].length, 2);

      expect(json['weaponStats']['fireRate'], 9.75);
      expect(json['weaponStats']['magazineSize'], 25);
    });

    test('should handle weapons without stats', () {
      // Arrange
      const weaponWithoutStats = WeaponModel(
        id: 'weapon-2',
        name: 'Classic',
        category: 'Sidearms',
        imageUrl: 'classic-icon-url',
        skins: [],
      );

      // Act
      final result = WeaponModel.fromJson(weaponWithoutStats.toJson());

      // Assert
      expect(result.stats, isNull);
      expect(result.skins, isEmpty);
    });
  });
}
