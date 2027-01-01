import 'package:dio/dio.dart';
import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/core/language_cubit.dart';
import 'package:new_block/core/network/dio_client.dart';
import 'package:new_block/features/weapons/data/datasources/weapons_remote_data_source.dart';
import 'package:new_block/features/weapons/data/models/weapon_model.dart';

class WeaponsRemoteDataSourceImpl implements WeaponsRemoteDataSource {
  final DioClient dioClient;
  final LanguageCubit languageCubit;

  WeaponsRemoteDataSourceImpl({
    required this.dioClient,
    required this.languageCubit,
  });

  @override
  Future<List<WeaponModel>> getWeapons() async {
    try {
      final currentLanguage = languageCubit.state;

      final response = await dioClient.dio.get(
        '/weapons',
        queryParameters: {'language': currentLanguage},
      );

      final responseData = response.data;

      if (responseData is! Map<String, dynamic> ||
          responseData['data'] is! List) {
        throw const ServerFailure('Invalid weapons response format.');
      }

      final List results = responseData['data'] as List;
      final List<WeaponModel> weapons = [];

      for (final item in results) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid weapon item in API response.');
        }

        weapons.add(WeaponModel.fromJson(item));
      }

      return weapons;
    } on DioException catch (e) {
      if (e.error is Failure) {
        throw e.error as Failure;
      }

      if (e.response != null) {
        throw ServerFailure(
          'Failed to load weapons (HTTP ${e.response?.statusCode}).',
        );
      }

      rethrow;
    } on FormatException catch (e) {
      throw ServerFailure('Invalid weapons response data: ${e.message}');
    }
  }
}
