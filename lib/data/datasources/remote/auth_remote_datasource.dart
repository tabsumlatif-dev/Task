
import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/network/dio_client.dart';
import '../../models/login_request_dto.dart';
import '../../models/login_response_dto.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponseDto> login({
    required String username,
    required String password,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<LoginResponseDto> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dioClient.dio.post(
        ApiConstants.loginEndpoint,
        data: LoginRequestDto(
          username: username,
          password: password,
        ).toJson(),
      );

      if (response.statusCode == 200) {
        return LoginResponseDto.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ServerException(
          message: 'Login failed: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
