import 'package:flutter_test/flutter_test.dart';
import 'package:new_block/features/agents/data/models/agent_model.dart';

const tAgentJson = <String, dynamic>{
  'uuid': 'jett-001',
  'displayName': 'Jett',
  'role': {'displayName': 'Duelist'},
  'displayIcon': 'https://example.com/jett-icon.png',
  'description': 'Jett is an agile fighter.',
  'fullPortrait': 'https://example.com/jett-full.png',
  'background': 'https://example.com/jett-background.png',
  'backgroundGradientColors': ['ff4655', '0f1923'],
  'abilities': [
    {
      'displayName': 'Cloudburst',
      'description': 'Throw a projectile that expands into a cloud.',
      'displayIcon': 'https://example.com/cloudburst.png',
    },
    {
      'displayName': 'Updraft',
      'description': 'Propel Jett high into the air.',
      'displayIcon': 'https://example.com/updraft.png',
    },
  ],
};

void main() {
  group('AgentModel', () {
    test('should preserve all fields through a JSON round trip', () {
      final originalAgent = AgentModel.fromJson(tAgentJson);
      final restoredAgent = AgentModel.fromJson(originalAgent.toJson());

      expect(restoredAgent.toJson(), equals(tAgentJson));
      expect(restoredAgent.id, 'jett-001');
      expect(restoredAgent.name, 'Jett');
      expect(restoredAgent.role, 'Duelist');
      expect(restoredAgent.backgroundColors, ['#ff4655', '#0f1923']);
      expect(restoredAgent.abilities.length, 2);
      expect(restoredAgent.abilities.first.name, 'Cloudburst');
      expect(restoredAgent.abilities.last.name, 'Updraft');
    });

    test('should serialize all agent fields into JSON', () {
      final agent = AgentModel.fromJson(tAgentJson);

      expect(agent.toJson(), equals(tAgentJson));
    });

    test('should throw FormatException when UUID is missing', () {
      final json = Map<String, dynamic>.from(tAgentJson)..remove('uuid');

      expect(() => AgentModel.fromJson(json), throwsFormatException);
    });

    test('should throw FormatException when display name is empty', () {
      final json = Map<String, dynamic>.from(tAgentJson)..['displayName'] = '';

      expect(() => AgentModel.fromJson(json), throwsFormatException);
    });

    test('should throw FormatException when role has an invalid type', () {
      final json = Map<String, dynamic>.from(tAgentJson)..['role'] = 'Duelist';

      expect(() => AgentModel.fromJson(json), throwsFormatException);
    });

    test('should throw FormatException when abilities is not a list', () {
      final json = Map<String, dynamic>.from(tAgentJson)
        ..['abilities'] = 'invalid';

      expect(() => AgentModel.fromJson(json), throwsFormatException);
    });

    test(
      'should throw FormatException when an ability has an invalid type',
      () {
        final json = Map<String, dynamic>.from(tAgentJson)
          ..['abilities'] = ['invalid'];

        expect(() => AgentModel.fromJson(json), throwsFormatException);
      },
    );

    test('should throw FormatException when a gradient color is invalid', () {
      final json = Map<String, dynamic>.from(tAgentJson)
        ..['backgroundGradientColors'] = ['invalid-color'];

      expect(() => AgentModel.fromJson(json), throwsFormatException);
    });
  });
}
