import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:waslaa/core/class/statusrequest.dart';
import 'package:waslaa/core/function/chickinternet.dart';

class Curd {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15), // Connection timeout
      receiveTimeout: const Duration(seconds: 15), // Receiving timeout
      headers: {
        'Content-Type': 'application/json',
      },
    ),
  );

  Future<Either<StatusRequest, Map>> postData(String linkUrl, Map data) async {
    try {
      if (await ChickInternet()) {
        Response response = await _dio.post(linkUrl, data: data);
        if (response.statusCode == 200 || response.statusCode == 201) {
          return Right(response.data);
        } else {
          return const Left(StatusRequest.serverfailure);
        }
      } else {
        return const Left(StatusRequest.offlinefailure);
      }
    } on DioException catch (e) {
      print('Dio error: ${e.message}'); // طباعة تفاصيل الخطأ
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        print('Connection timeout or receive timeout occurred');
        return const Left(StatusRequest.timeoutfailure);
      } else if (e.type == DioExceptionType.badResponse) {
        print('Bad response from server');
        return const Left(StatusRequest.serverfailure);
      } else {
        print('Unknown error occurred');
        return const Left(StatusRequest.unknownfailure);
      }
    } catch (e) {
      print('Error: $e'); // Log the error
      return const Left(StatusRequest.unknownfailure);
    }
  }
}
