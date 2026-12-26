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
    // Remove HTML tags from API text fields.
    String cleanHtml(String? text) {
      if (text == null) return '';
      return text.replaceAll(RegExp(r'<[^>]*>'), '');
    }

    // Parse agent abilities.
    final List<Ability> abilitiesList =
        (json['abilities'] as List<dynamic>? ?? [])
            .map(
              (ability) => Ability(
                name: ability['displayName'] ?? 'Unknown',
                description: cleanHtml(ability['description']),
                iconUrl: ability['displayIcon'] ?? '',
              ),
            )
            .toList();

    // Parse background gradient colors.
    final List<String> colors =
        (json['backgroundGradientColors'] as List<dynamic>? ??
                ['#ff4655', '#0f1923'])
            .map((color) => '#${color.toString().substring(0, 6)}')
            .toList();

    return AgentModel(
      id: json['uuid'] ?? '',
      name: json['displayName'] ?? 'Unknown',
      role: json['role'] != null ? json['role']['displayName'] : 'No Role',
      imageUrl: json['displayIcon'] ?? '',
      description: cleanHtml(json['description']),
      fullPortrait: json['fullPortrait'] ?? json['displayIcon'] ?? '',
      backgroundImage: json['background'] ?? '',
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
