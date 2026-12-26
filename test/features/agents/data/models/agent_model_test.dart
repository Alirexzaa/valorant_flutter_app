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
      // Arrange & Act
      final originalAgent = AgentModel.fromJson(tAgentJson);

      final restoredAgent = AgentModel.fromJson(originalAgent.toJson());

      // Assert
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

      final json = agent.toJson();

      expect(json, equals(tAgentJson));
    });
  });
}
