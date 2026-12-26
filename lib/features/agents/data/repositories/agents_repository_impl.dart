import 'dart:developer' as developer;

import 'package:fpdart/fpdart.dart';
import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/features/agents/domain/entities/agent.dart';
import 'package:new_block/features/agents/domain/repositories/agents_repository.dart';
import 'package:new_block/features/agents/data/datasources/agents_local_data_source.dart';
import 'package:new_block/features/agents/data/datasources/agents_remote_data_source.dart';

class AgentsRepositoryImpl implements AgentsRepository {
  final AgentsRemoteDataSource remoteDataSource;
  final AgentsLocalDataSource localDataSource;

  AgentsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<Agent>>> getAgents() async {
    try {
      // Fetch agents from the remote data source.
      final remoteAgents = await remoteDataSource.getAgents();

      // Cache the remote data without affecting the successful API result.
      try {
        await localDataSource.cacheAgents(remoteAgents);
      } catch (cacheError, stackTrace) {
        developer.log(
          'Failed to cache remote agents',
          name: 'AgentsRepositoryImpl',
          error: cacheError,
          stackTrace: stackTrace,
        );
      }

      return Right(remoteAgents);
    } catch (remoteError, stackTrace) {
      developer.log(
        'Failed to fetch remote agents. Trying local cache.',
        name: 'AgentsRepositoryImpl',
        error: remoteError,
        stackTrace: stackTrace,
      );

      // Fall back to locally cached agents.
      try {
        final localAgents = await localDataSource.getLastAgents();
        return Right(localAgents);
      } catch (cacheError, cacheStackTrace) {
        developer.log(
          'Failed to retrieve cached agents',
          name: 'AgentsRepositoryImpl',
          error: cacheError,
          stackTrace: cacheStackTrace,
        );

        return const Left(
          CacheFailure('No internet and no cached data available.'),
        );
      }
    }
  }
}
