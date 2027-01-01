import 'package:new_block/features/agents/domain/entities/agent.dart';

class AgentModel extends Agent {
  const AgentModel({
    required super.id,
    required super.name,
    required super.role,
    required super.imageUrl,
    required super.description,
    required super.fullPortrait,
    required super.backgroundImage,
    required super.backgroundColors,
    required super.abilities,
  });

  factory AgentModel.fromJson(Map<String, dynamic> json) {
    String requiredString(Map<String, dynamic> data, String key) {
      final value = data[key];

      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Invalid or missing "$key" in agent data.');
      }

      return value;
    }

    String optionalString(Map<String, dynamic> data, String key) {
      final value = data[key];

      if (value == null) {
        return '';
      }

      if (value is! String) {
        throw FormatException('Invalid "$key" in agent data.');
      }

      return value;
    }

    String cleanHtml(String text) {
      return text.replaceAll(RegExp(r'<[^>]*>'), '');
    }

    // Parse agent role.
    final roleJson = json['role'];
    String role = 'No Role';

    if (roleJson != null) {
      if (roleJson is! Map<String, dynamic>) {
        throw const FormatException('Invalid "role" in agent data.');
      }

      final roleName = optionalString(roleJson, 'displayName');

      if (roleName.isNotEmpty) {
        role = roleName;
      }
    }

    // Parse agent abilities.
    final abilitiesJson = json['abilities'];
    final List<Ability> abilitiesList = [];

    if (abilitiesJson != null) {
      if (abilitiesJson is! List) {
        throw const FormatException('Invalid "abilities" in agent data.');
      }

      for (final ability in abilitiesJson) {
        if (ability is! Map<String, dynamic>) {
          throw const FormatException('Invalid ability in agent data.');
        }

        final abilityName = optionalString(ability, 'displayName');

        abilitiesList.add(
          Ability(
            name: abilityName.isEmpty ? 'Unknown' : abilityName,
            description: cleanHtml(optionalString(ability, 'description')),
            iconUrl: optionalString(ability, 'displayIcon'),
          ),
        );
      }
    }

    // Parse background gradient colors.
    const defaultColors = ['#ff4655', '#0f1923'];

    final colorsJson = json['backgroundGradientColors'];
    final List<String> colors = [];

    if (colorsJson == null) {
      colors.addAll(defaultColors);
    } else {
      if (colorsJson is! List) {
        throw const FormatException(
          'Invalid "backgroundGradientColors" in agent data.',
        );
      }

      for (final color in colorsJson) {
        if (color is! String ||
            !RegExp(r'^[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$').hasMatch(color)) {
          throw const FormatException(
            'Invalid background gradient color in agent data.',
          );
        }

        colors.add('#${color.substring(0, 6)}');
      }
    }

    // Parse image fields.
    final imageUrl = optionalString(json, 'displayIcon');
    final fullPortrait = optionalString(json, 'fullPortrait');

    return AgentModel(
      id: requiredString(json, 'uuid'),
      name: requiredString(json, 'displayName'),
      role: role,
      imageUrl: imageUrl,
      description: cleanHtml(optionalString(json, 'description')),
      fullPortrait: fullPortrait.isEmpty ? imageUrl : fullPortrait,
      backgroundImage: optionalString(json, 'background'),
      backgroundColors: colors,
      abilities: abilitiesList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': id,
      'displayName': name,
      'role': {'displayName': role},
      'displayIcon': imageUrl,
      'description': description,
      'fullPortrait': fullPortrait,
      'background': backgroundImage,
      'backgroundGradientColors': backgroundColors
          .map((color) => color.replaceFirst(RegExp(r'^#'), ''))
          .toList(),
      'abilities': abilities
          .map(
            (ability) => {
              'displayName': ability.name,
              'description': ability.description,
              'displayIcon': ability.iconUrl,
            },
          )
          .toList(),
    };
  }
}
