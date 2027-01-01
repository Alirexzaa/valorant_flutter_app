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
      final List<MapModel> maps = [];

      for (final item in results) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid map item in API response.');
        }

        maps.add(MapModel.fromJson(item));
      }

      return maps;
    } on DioException catch (e) {
      if (e.error is Failure) {
        throw e.error as Failure;
      }

      if (e.response != null) {
        throw ServerFailure(
          'Failed to load maps (HTTP ${e.response?.statusCode}).',
        );
      }

      rethrow;
    } on FormatException catch (e) {
      throw ServerFailure('Invalid maps response data: ${e.message}');
    }
  }
}
