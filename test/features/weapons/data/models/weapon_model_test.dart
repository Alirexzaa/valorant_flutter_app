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

  group('WeaponModel', () {
    test('should preserve all fields through a JSON round trip', () {
      final json = tWeapon.toJson();
      final result = WeaponModel.fromJson(json);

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
      final json = tWeapon.toJson();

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
      const weaponWithoutStats = WeaponModel(
        id: 'weapon-2',
        name: 'Classic',
        category: 'Sidearms',
        imageUrl: 'classic-icon-url',
        skins: [],
      );

      final result = WeaponModel.fromJson(weaponWithoutStats.toJson());

      expect(result.stats, isNull);
      expect(result.skins, isEmpty);
    });

    test('should throw when UUID is missing', () {
      final json = Map<String, dynamic>.from(tWeapon.toJson())..remove('uuid');

      expect(() => WeaponModel.fromJson(json), throwsFormatException);
    });

    test('should throw when category has an invalid type', () {
      final json = Map<String, dynamic>.from(tWeapon.toJson())
        ..['category'] = 123;

      expect(() => WeaponModel.fromJson(json), throwsFormatException);
    });

    test('should throw when skins is not a list', () {
      final json = Map<String, dynamic>.from(tWeapon.toJson())
        ..['skins'] = 'invalid';

      expect(() => WeaponModel.fromJson(json), throwsFormatException);
    });

    test('should throw when a skin has an invalid type', () {
      final json = Map<String, dynamic>.from(tWeapon.toJson())
        ..['skins'] = ['invalid'];

      expect(() => WeaponModel.fromJson(json), throwsFormatException);
    });

    test('should throw when weapon stats are incomplete', () {
      final json = Map<String, dynamic>.from(tWeapon.toJson())
        ..['weaponStats'] = {'fireRate': 9.75, 'magazineSize': 25};

      expect(() => WeaponModel.fromJson(json), throwsFormatException);
    });

    test('should throw when a weapon stat has an invalid type', () {
      final json = Map<String, dynamic>.from(tWeapon.toJson())
        ..['weaponStats'] = {
          'fireRate': 'invalid',
          'magazineSize': 25,
          'reloadTimeSeconds': 2.5,
          'equipTimeSeconds': 0.75,
          'runSpeedMultiplier': 0.8,
        };

      expect(() => WeaponModel.fromJson(json), throwsFormatException);
    });

    test('should handle empty weapon stats', () {
      final json = Map<String, dynamic>.from(tWeapon.toJson())
        ..['weaponStats'] = <String, dynamic>{};

      final result = WeaponModel.fromJson(json);

      expect(result.stats, isNull);
    });

    test('should throw when a weapon stat is negative', () {
      final json = Map<String, dynamic>.from(tWeapon.toJson())
        ..['weaponStats'] = {
          'fireRate': -1,
          'magazineSize': 25,
          'reloadTimeSeconds': 2.5,
          'equipTimeSeconds': 0.75,
          'runSpeedMultiplier': 0.8,
        };

      expect(() => WeaponModel.fromJson(json), throwsFormatException);
    });

    test('should find video URL in a later chroma entry', () {
      final json = Map<String, dynamic>.from(tWeapon.toJson())
        ..['skins'] = [
          {
            'displayName': 'Test Skin',
            'chromas': [
              {'streamedVideo': null},
              {'streamedVideo': 'later-chroma-video'},
            ],
            'levels': [],
          },
        ];

      final result = WeaponModel.fromJson(json);

      expect(result.skins.first.videoUrl, 'later-chroma-video');
    });

    test('should find video URL in levels when chromas have no video', () {
      final json = Map<String, dynamic>.from(tWeapon.toJson())
        ..['skins'] = [
          {
            'displayName': 'Test Skin',
            'chromas': [
              {'streamedVideo': null},
            ],
            'levels': [
              {'streamedVideo': 'level-video'},
            ],
          },
        ];

      final result = WeaponModel.fromJson(json);

      expect(result.skins.first.videoUrl, 'level-video');
    });
  });
}
