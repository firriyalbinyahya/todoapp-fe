import 'package:dio/dio.dart';
import 'storage.dart';
import '../models/task.dart';

class Api {
  static Dio dio = Dio(BaseOptions(
    baseUrl: 'https://todo-app-backend-production-8d63.up.railway.app',
    connectTimeout: Duration(seconds: 10),
    receiveTimeout: Duration(seconds: 10),
  ))
    ..interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (options.path.contains('/login') || options.path.contains('/register')) {
          return handler.next(options);
        }

        final token = await Storage.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
          print("Token ditambahkan: $token");
        } else {
          print("Token tidak ditemukan, request tanpa auth header.");
        }

        return handler.next(options);
      },
      onError: (DioException e, handler) {
        print("Terjadi kesalahan API: ${e.response?.statusCode} - ${e.response?.data}");
        return handler.next(e);
      },
    ));


  static Future<Response> get(String path) async {
    try {
      final response = await dio.get(path);
      return response;
    } catch (e) {
      throw Exception('Gagal mengambil data dari $path: $e');
    }
  }


  static Future<Response> post(String path, dynamic data) async {
    try {
      return await dio.post(path, data: data);
    } catch (e) {
      throw Exception('Gagal mengirim data ke $path: $e');
    }
  }

  static Future<Response> put(String path, dynamic data) async {
    try {
      return await dio.put(path, data: data);
    } catch (e) {
      throw Exception('Gagal mengirim data ke $path: $e');
    }
  }

  static Future<Response> delete(String path) async {
    try {
      return await dio.delete(path);
    } catch (e) {
      throw Exception('Gagal menghapus data di $path: $e');
    }
  }

  // Fungsi khusus untuk mengambil daftar task
  static Future<List<Task>> getTasks() async {
    try {
      final response = await get('/tasks');
      print(response);

      if (response.statusCode == 200) {
        List<dynamic> tasksJson = response.data['tasks'];
        return tasksJson.map((task) => Task.fromJson(task)).toList();
      } else {
        throw Exception('Gagal mengambil daftar tugas');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan saat mengambil task: $e');
    }
  }
}