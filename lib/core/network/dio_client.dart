import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../errors/exceptions.dart';
import '../errors/failures.dart';

/// Dio client wrapper with error handling
class DioClient {
  DioClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {
          ApiConstants.contentTypeHeader: ApiConstants.applicationJson,
        },
      ),
    );

    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
      ),
    );
  }

  late final Dio _dio;

  Dio get dio => _dio;

  /// Handle Dio errors and convert to exceptions
  Exception handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException(
          message: 'Connection timeout. Please check your internet connection.',
        );
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 401) {
          return AuthException(message: 'Unauthorized. Please login again.');
        } else if (statusCode == 404) {
          // For 404, include more context about what was not found
          return ServerException(
            message: 'Resource not found (404). This may be a locally-added item.',
          );
        } else if (statusCode != null && statusCode >= 500) {
          return ServerException(message: 'Server error. Please try again later.');
        }
        return ServerException(
          message: error.response?.data?['message'] as String? ?? 'An error occurred',
        );
      case DioExceptionType.cancel:
        return NetworkException(message: 'Request cancelled.');
      case DioExceptionType.unknown:
        if (error.message?.contains('SocketException') == true) {
          return NetworkException(
            message: 'No internet connection. Please check your network.',
          );
        }
        return NetworkException(
          message: error.message ?? 'An unknown error occurred',
        );
      default:
        return NetworkException(message: 'Network error occurred');
    }
  }

  /// Convert exception to failure
  Failure exceptionToFailure(Exception exception) {
    if (exception is NetworkException) {
      return NetworkFailure(message: exception.message);
    } else if (exception is ServerException) {
      return ServerFailure(message: exception.message);
    } else if (exception is AuthException) {
      return AuthFailure(message: exception.message);
    } else if (exception is CacheException) {
      return CacheFailure(message: exception.message);
    } else if (exception is ValidationException) {
      return ValidationFailure(message: exception.message);
    }
    return UnknownFailure(message: exception.toString());
  }
}
