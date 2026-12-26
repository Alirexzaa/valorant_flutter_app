import 'dart:developer' as developer;

import 'package:fpdart/fpdart.dart';
import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/features/weapons/domain/entities/weapon.dart';
import 'package:new_block/features/weapons/domain/repositories/weapons_repository.dart';
import 'package:new_block/features/weapons/data/datasources/weapons_local_data_source.dart';
import 'package:new_block/features/weapons/data/datasources/weapons_remote_data_source.dart';

class WeaponsRepositoryImpl implements WeaponsRepository {
  final WeaponsRemoteDataSource remoteDataSource;
  final WeaponsLocalDataSource localDataSource;

  WeaponsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<Weapon>>> getWeapons() async {
    try {
      // Fetch weapons from the remote data source.
      final remoteWeapons = await remoteDataSource.getWeapons();

      // Cache remote data without affecting a successful API result.
      try {
        await localDataSource.cacheWeapons(remoteWeapons);
      } catch (cacheError, stackTrace) {
        developer.log(
          'Failed to cache remote weapons',
          name: 'WeaponsRepositoryImpl',
          error: cacheError,
          stackTrace: stackTrace,
        );
      }

      return Right(remoteWeapons);
    } on Failure catch (remoteFailure, stackTrace) {
      developer.log(
        'Remote request failed. Trying local cache.',
        name: 'WeaponsRepositoryImpl',
        error: remoteFailure,
        stackTrace: stackTrace,
      );

      try {
        final localWeapons = await localDataSource.getLastWeapons();
        return Right(localWeapons);
      } catch (cacheError, cacheStackTrace) {
        developer.log(
          'Failed to retrieve cached weapons',
          name: 'WeaponsRepositoryImpl',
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
