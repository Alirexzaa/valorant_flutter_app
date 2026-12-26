import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:new_block/features/agents/data/datasources/agents_local_data_source_impl.dart';
import 'package:new_block/features/agents/data/models/agent_model.dart';
import 'package:new_block/features/agents/domain/entities/agent.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences sharedPreferences;
  late AgentsLocalDataSourceImpl dataSource;

  const tAgent = AgentModel(
    id: 'jett-001',
    name: 'Jett',
    role: 'Duelist',
    imageUrl: 'https://example.com/jett-icon.png',
    description: 'Jett is an agile fighter.',
    fullPortrait: 'https://example.com/jett-full.png',
    backgroundImage: 'https://example.com/jett-background.png',
    backgroundColors: ['#ff4655', '#0f1923'],
    abilities: [
      Ability(
        name: 'Cloudburst',
        description: 'Throw a projectile that expands into a cloud.',
        iconUrl: 'https://example.com/cloudburst.png',
      ),
      Ability(
        name: 'Updraft',
        description: 'Propel Jett high into the air.',
        iconUrl: 'https://example.com/updraft.png',
      ),
    ],
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    sharedPreferences = await SharedPreferences.getInstance();

    dataSource = AgentsLocalDataSourceImpl(
      sharedPreferences: sharedPreferences,
    );
  });

  group('AgentsLocalDataSourceImpl', () {
    test('should cache and retrieve complete agent data', () async {
      // Arrange & Act
      await dataSource.cacheAgents([tAgent]);

      final result = await dataSource.getLastAgents();

      // Assert
      expect(result, hasLength(1));

      final cachedAgent = result.first;

      expect(cachedAgent.id, tAgent.id);
      expect(cachedAgent.name, tAgent.name);
      expect(cachedAgent.role, tAgent.role);
      expect(cachedAgent.imageUrl, tAgent.imageUrl);
      expect(cachedAgent.description, tAgent.description);
      expect(cachedAgent.fullPortrait, tAgent.fullPortrait);
      expect(cachedAgent.backgroundImage, tAgent.backgroundImage);

      expect(cachedAgent.backgroundColors, equals(tAgent.backgroundColors));

      expect(cachedAgent.toJson(), equals(tAgent.toJson()));
    });

    test('should throw an exception when no cached data exists', () async {
      // Act & Assert
      expect(() => dataSource.getLastAgents(), throwsA(isA<Exception>()));
    });
  });
}
