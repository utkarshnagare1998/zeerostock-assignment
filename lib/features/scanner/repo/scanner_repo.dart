import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mime/mime.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import 'package:http_parser/http_parser.dart';
import 'package:http/http.dart' as http;

class ScannerRepo {
  static final _instance = ScannerRepo._internal();
  ScannerRepo._internal();

  factory ScannerRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  Future<Map<String, dynamic>> searchEmployee(File? image) async {
  if (image == null) return {'success': false, 'message': 'No image provided'};
  
  try {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('https://2rdsfz6mkg.execute-api.ap-south-1.amazonaws.com/search_employee/'),
    );
    
    // Add the client_id as a field
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId) ?? "5";
    request.fields['client_id'] = clientId;
    print("clientId: $clientId");
    
    // Add the file
    request.files.add(await http.MultipartFile.fromPath(
      'file',
      image.path,
      contentType: MediaType.parse(lookupMimeType(image.path) ?? 'image/jpeg'),
    ));
    
    var response = await request.send();
    var resBody = await response.stream.bytesToString();
    debugPrint('Search Response: $resBody');
    
    // Parse the response
    final Map<String, dynamic> responseData = json.decode(resBody);
    
    if (response.statusCode == 200) {
      return {
        'success': true,
        'data': responseData,
        'message': 'Employee found successfully'
      };
    } else {
      return {
        'success': false,
        'message': responseData['message'] ?? 'Failed to find employee'
      };
    }
  } catch (e) {
    debugPrint('Error in searchEmployee: $e');
    return {
      'success': false,
      'message': 'An error occurred during face recognition'
    };
  }
}
Future<Map<String, dynamic>> puntchInOut({
  required Map<String, dynamic> data,
  required String clientId,
  required String userId,
}) async {
  try {
    final url = Uri.parse(
      "https://dt1wp7hrm9.execute-api.ap-south-1.amazonaws.com/auth/api/attendance/user?client_id=$clientId&user_id=$userId",
    );

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    log("Attendance Response: ${response.body}");

    if (response.statusCode == 201) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      return responseData;
    } else {
      return {
        'success': false,
        'message': 'Server error: ${response.statusCode}'
      };
    }
  } catch (e) {
    log("Error in puntchInOut: $e");
    return {
      'success': false,
      'message': e.toString(),
    };
  }
}
}
