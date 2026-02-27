import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:noviindus/models/category.dart';
import 'package:noviindus/models/home.dart';
import 'package:noviindus/models/my_feed.dart';
import 'package:noviindus/models/post.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = "https://frijo.noviindus.in/api/";

  Future<PostApiResponse> otpVerified({
    required String countryCode,
    required String phone,
  }) async {
    try{
      final url = Uri.parse("${baseUrl}otp_verified");

      final request = http.MultipartRequest("POST", url);
      request.fields['country_code'] = countryCode;
      request.fields['phone'] = phone;

      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final decoded = jsonDecode(responseData);
      
      if (response.statusCode == 202) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", decoded['token']['access']);
        return PostApiResponse(success: true, message: 'Success');
      } else {
        return PostApiResponse(success: false, message: 'Failed');
      }
    }catch(e){
      return PostApiResponse(success: false, message: 'Failed');
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  Future<CategoryResponse> getCategoryList() async {
    try{
      final token = await getToken();

      final response = await http.get(
        Uri.parse("${baseUrl}category_list"),
        headers: {
          "Authorization": "Bearer $token",
        },
      );

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 202) {
        return CategoryResponse.fromJson(decoded);
      } else {
        return CategoryResponse(categories: [], status: false, message: 'Failed');
      }
    }catch(e){
      return CategoryResponse(categories: [], status: false, message: 'Failed');
    }
  }

  Future<HomeResponse> getHomeData() async {
    try {
      final token = await getToken();

      final response = await http.get(
        Uri.parse("${baseUrl}home"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 202) {
        final decoded = jsonDecode(response.body);
        return HomeResponse.fromJson(decoded);
      } else {
        throw Exception("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      return HomeResponse(
        results: [],
        user: null,
        status: false,
        next: false,
        message: "Something went wrong",
      );
    }
  }

  Future<MyFeedResponse> getMyFeed({required int page}) async {
    try {
      final token = await getToken();

      final response = await http.get(
        Uri.parse("${baseUrl}my_feed?page=$page"),
        headers: {
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return MyFeedResponse.fromJson(decoded);
      } else {
        final decoded = jsonDecode(response.body);
        throw Exception(decoded['message'] ?? "Failed to fetch feed");
      }
    } catch (e) {
      throw Exception("Something went wrong: $e");
    }
  }

  Future<void> uploadFeed({
    required File video,
    required File image,
    required String desc,
    required List<int> categories,
    required String token,
    required Function(double) onProgress,
  }) async {
    Dio dio = Dio();

    FormData formData = FormData.fromMap({
      "video": await MultipartFile.fromFile(video.path, filename: "video.mp4"),
      "image": await MultipartFile.fromFile(image.path, filename: "thumb.jpg"),
      "desc": desc,
      "category": categories,
    });

    await dio.post(
      "${baseUrl}my_feed",
      data: formData,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
      onSendProgress: (sent, total) {
        onProgress(sent / total);
      },
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
  }
}