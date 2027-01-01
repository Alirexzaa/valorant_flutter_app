import 'package:new_block/features/weapons/domain/entities/weapon.dart';

class WeaponModel extends Weapon {
  const WeaponModel({
    required super.id,
    required super.name,
    required super.category,
    required super.imageUrl,
    required super.skins,
    super.stats,
  });

  factory WeaponModel.fromJson(Map<String, dynamic> json) {
    String requiredString(Map<String, dynamic> data, String key) {
      final value = data[key];

      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Invalid or missing "$key" in weapon data.');
      }

      return value;
    }

    String optionalString(Map<String, dynamic> data, String key) {
      final value = data[key];

      if (value == null) return '';

      if (value is! String) {
        throw FormatException('Invalid "$key" in weapon data.');
      }

      return value;
    }

    double requiredDouble(Map<String, dynamic> data, String key) {
      final value = data[key];

      if (value is! num || !value.isFinite || value < 0) {
        throw FormatException('Invalid or missing "$key" in weapon stats.');
      }

      return value.toDouble();
    }

    int requiredInt(Map<String, dynamic> data, String key) {
      final value = data[key];

      if (value is! int || value < 0) {
        throw FormatException('Invalid or missing "$key" in weapon stats.');
      }

      return value;
    }

    Map<String, dynamic> requiredMap(dynamic value, String fieldName) {
      if (value is! Map<String, dynamic>) {
        throw FormatException('Invalid "$fieldName" in weapon data.');
      }

      return value;
    }

    // Parse weapon skins.
    final skinsJson = json['skins'];
    final List<WeaponSkin> skinsList = [];

    if (skinsJson != null) {
      if (skinsJson is! List) {
        throw const FormatException('Invalid "skins" in weapon data.');
      }

      for (final skin in skinsJson) {
        final skinJson = requiredMap(skin, 'skin');

        String? videoUrl;

        for (final field in ['chromas', 'levels']) {
          if (videoUrl != null) break;

          final videosJson = skinJson[field];

          if (videosJson == null) continue;

          if (videosJson is! List) {
            throw FormatException('Invalid "$field" in weapon skin.');
          }

          for (final videoEntry in videosJson) {
            final videoJson = requiredMap(videoEntry, field);
            final video = videoJson['streamedVideo'];

            if (video != null && video is! String) {
              throw const FormatException(
                'Invalid "streamedVideo" in weapon skin.',
              );
            }

            if (video is String && video.isNotEmpty) {
              videoUrl = video;
              break;
            }
          }
        }

        final skinName = optionalString(skinJson, 'displayName');

        skinsList.add(
          WeaponSkin(
            name: skinName.isEmpty ? 'Unknown Skin' : skinName,
            displayIcon: optionalString(skinJson, 'displayIcon'),
            videoUrl: videoUrl,
          ),
        );
      }
    }

    // Parse optional weapon stats.
    WeaponStats? stats;

    final statsJson = json['weaponStats'];

    if (statsJson != null) {
      final data = requiredMap(statsJson, 'weaponStats');

      if (data.isNotEmpty) {
        stats = WeaponStats(
          fireRate: requiredDouble(data, 'fireRate'),
          magazineSize: requiredInt(data, 'magazineSize'),
          reloadTimeSeconds: requiredDouble(data, 'reloadTimeSeconds'),
          equipTimeSeconds: requiredDouble(data, 'equipTimeSeconds'),
          runSpeedMultiplier: requiredDouble(data, 'runSpeedMultiplier'),
        );
      }
    }

    // Parse weapon category.
    final category = requiredString(json, 'category');

    return WeaponModel(
      id: requiredString(json, 'uuid'),
      name: requiredString(json, 'displayName'),
      category: category.replaceAll('EEquippableCategory::', ''),
      imageUrl: optionalString(json, 'displayIcon'),
      skins: skinsList,
      stats: stats,
    );
  }

  Map<String, dynamic> toJson() {
    final weaponStats = stats;

    return {
      'uuid': id,
      'displayName': name,
      'category': category,
      'displayIcon': imageUrl,
      'skins': skins.map((skin) {
        return {
          'displayName': skin.name,
          'displayIcon': skin.displayIcon,
          'chromas': skin.videoUrl == null
              ? []
              : [
                  {'streamedVideo': skin.videoUrl},
                ],
        };
      }).toList(),
      'weaponStats': weaponStats == null
          ? null
          : {
              'fireRate': weaponStats.fireRate,
              'magazineSize': weaponStats.magazineSize,
              'reloadTimeSeconds': weaponStats.reloadTimeSeconds,
              'equipTimeSeconds': weaponStats.equipTimeSeconds,
              'runSpeedMultiplier': weaponStats.runSpeedMultiplier,
            },
    };
  }
}
