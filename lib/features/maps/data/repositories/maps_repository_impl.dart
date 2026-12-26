import 'dart:developer' as developer;

import 'package:fpdart/fpdart.dart';
import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/features/maps/data/datasources/maps_local_data_source.dart';
import 'package:new_block/features/maps/data/datasources/maps_remote_data_source.dart';
import 'package:new_block/features/maps/domain/entities/map.dart';
import 'package:new_block/features/maps/domain/repositories/maps_repository.dart';

class MapsRepositoryImpl implements MapsRepository {
  final MapsRemoteDataSource remoteDataSource;
  final MapsLocalDataSource localDataSource;

  MapsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<ValorantMap>>> getMaps() async {
    try {
      // Fetch maps from the remote data source.
      final remoteMaps = await remoteDataSource.getMaps();

      // Cache remote data without affecting a successful API result.
      try {
        await localDataSource.cacheMaps(remoteMaps);
      } catch (cacheError, stackTrace) {
        developer.log(
          'Failed to cache remote maps',
          name: 'MapsRepositoryImpl',
          error: cacheError,
          stackTrace: stackTrace,
        );
      }

      return Right(remoteMaps);
    } on Failure catch (remoteFailure, stackTrace) {
      developer.log(
        'Remote request failed. Trying local cache.',
        name: 'MapsRepositoryImpl',
        error: remoteFailure,
        stackTrace: stackTrace,
      );

      try {
        final localMaps = await localDataSource.getLastMaps();
        return Right(localMaps);
      } catch (cacheError, cacheStackTrace) {
        developer.log(
          'Failed to retrieve cached maps',
          name: 'MapsRepositoryImpl',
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
