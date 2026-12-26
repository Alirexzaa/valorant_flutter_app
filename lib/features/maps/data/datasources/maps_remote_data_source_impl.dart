import 'package:dio/dio.dart';
import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/core/language_cubit.dart';
import 'package:new_block/core/network/dio_client.dart';
import 'package:new_block/features/maps/data/datasources/maps_remote_data_source.dart';
import 'package:new_block/features/maps/data/models/map_model.dart';

class MapsRemoteDataSourceImpl implements MapsRemoteDataSource {
  final DioClient dioClient;
  final LanguageCubit languageCubit;

  MapsRemoteDataSourceImpl({
    required this.dioClient,
    required this.languageCubit,
  });

  @override
  Future<List<MapModel>> getMaps() async {
    try {
      final currentLanguage = languageCubit.state;

      final response = await dioClient.dio.get(
        '/maps',
        queryParameters: {'language': currentLanguage},
      );

      final responseData = response.data;

      if (responseData is! Map<String, dynamic> ||
          responseData['data'] is! List) {
        throw const ServerFailure('Invalid maps response format.');
      }

      final List results = responseData['data'] as List;

      return results.map((json) => MapModel.fromJson(json)).toList();
    } on DioException catch (e) {
      // Preserve failures created by DioClient interceptors.
      if (e.error is Failure) {
        throw e.error as Failure;
      }

      // Convert HTTP response errors into ServerFailure.
      if (e.response != null) {
        throw ServerFailure(
          'Failed to load maps (HTTP ${e.response?.statusCode}).',
        );
      }

      // Preserve unexpected Dio exceptions.
      rethrow;
    }
  }
}
