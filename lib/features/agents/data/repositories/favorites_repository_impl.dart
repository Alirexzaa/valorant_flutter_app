import 'dart:developer' as developer;

import 'package:fpdart/fpdart.dart';
import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/features/agents/data/datasources/favorites_remote_data_source.dart';
import 'package:new_block/features/agents/domain/repositories/favorites_repository.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesRemoteDataSource remoteDataSource;

  FavoritesRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, void>> toggleFavorite(
    String agentId,
    bool isFavorite,
  ) async {
    try {
      await remoteDataSource.toggleFavorite(agentId, isFavorite);
      return const Right(null);
    } catch (error, stackTrace) {
      developer.log(
        'Failed to update favorite',
        name: 'FavoritesRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );

      return Left(ServerFailure('Failed to update favorite: $error'));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getFavoriteIds() async {
    try {
      final favoriteIds = await remoteDataSource.getFavoriteIds();
      return Right(favoriteIds);
    } catch (e) {
      return const Left(ServerFailure('Failed to load favorites'));
    }
  }
}
