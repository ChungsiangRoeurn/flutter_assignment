// =======================>> Third-party Packages
import 'package:dio/dio.dart';

// =======================>> Local Utilities
import 'package:calendar/utils/dio.client.dart';
import 'package:calendar/utils/help_util.dart';

// =======================>> Shared Components
import '../shared/error/error_type.dart';

class AuthService {
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await DioClient.dio.post(
        "/account/auth/login",
        data: {
          "username": username,
          "password": password,
          "platform": "Mobile",
        },
      );
      return response.data;
    } on DioException catch (dioError) {
      if (dioError.response != null) {
        printError(
          errorMessage: ErrorType.requestError,
          statusCode: dioError.response!.statusCode,
        );
        throw Exception(ErrorType.requestError);
      } else {
        printError(errorMessage: ErrorType.networkError, statusCode: null);
        throw Exception(ErrorType.networkError);
      }
    } catch (e) {
      printError(errorMessage: 'Something went wrong.', statusCode: 500);
      throw Exception(ErrorType.unexpectedError);
    }
  }

  Future<Map<String, dynamic>> switchRole({
    required String defRoleId,
    required String swRoleId,
  }) async {
    try {
      final response = await DioClient.dio.post(
        "/account/auth/switch?role_id=$defRoleId",
        data: {"role_id": swRoleId},
      );
      print("🔍 Raw API Response: ${response.data}");
      if (response.data is! Map<String, dynamic>) {
        throw Exception(
          'Invalid response format: Expected Map<String, dynamic>',
        );
      }
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      print("❌ DioException in switchRole: ${e.response?.data ?? e.message}");
      throw Exception(
        'Failed to switch role: ${e.response?.data ?? e.message}',
      );
    } catch (e) {
      print("❌ Unexpected error in switchRole: $e");
      rethrow;
    }
  }
}
