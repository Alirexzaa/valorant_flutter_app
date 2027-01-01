import 'package:dio/dio.dart';
import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/core/language_cubit.dart';
import 'package:new_block/core/network/dio_client.dart';
import 'package:new_block/features/agents/data/datasources/agents_remote_data_source.dart';
import 'package:new_block/features/agents/data/models/agent_model.dart';

class AgentsRemoteDataSourceImpl implements AgentsRemoteDataSource {
  final DioClient dioClient;
  final LanguageCubit languageCubit;

  AgentsRemoteDataSourceImpl({
    required this.dioClient,
    required this.languageCubit,
  });

  @override
  Future<List<AgentModel>> getAgents() async {
    try {
      final currentLanguage = languageCubit.state;

      final response = await dioClient.dio.get(
        '/agents',
        queryParameters: {
          'isPlayableCharacter': true,
          'language': currentLanguage,
        },
      );

      final responseData = response.data;

      if (responseData is! Map<String, dynamic> ||
          responseData['data'] is! List) {
        throw const ServerFailure('Invalid agents response format.');
      }

      final List results = responseData['data'] as List;
      final List<AgentModel> agents = [];

      for (final item in results) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid agent item in API response.');
        }

        agents.add(AgentModel.fromJson(item));
      }

      return agents;
    } on DioException catch (e) {
      if (e.error is Failure) {
        throw e.error as Failure;
      }

      if (e.response != null) {
        throw ServerFailure(
          'Failed to load agents (HTTP ${e.response?.statusCode}).',
        );
      }

      rethrow;
    } on FormatException catch (e) {
      throw ServerFailure('Invalid agents response data: ${e.message}');
    }
  }
}
