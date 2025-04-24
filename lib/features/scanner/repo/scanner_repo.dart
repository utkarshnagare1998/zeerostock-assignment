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

  Future<void> searchEmployee(File? image) async {
    if (image == null) return;

    var request = http.MultipartRequest(
      'POST',
      Uri.parse(
          'https://2rdsfz6mkg.execute-api.ap-south-1.amazonaws.com/search_employee/'),
    );

    // Add the client_id as a field
    request.fields['client_id'] =
        "5";
    print("clientId :${GetStorage().read(LocalStorageKeyStrings.clientId)}");
    // Add the file
    request.files.add(await http.MultipartFile.fromPath(
      'file',
      image.path,
      contentType: MediaType.parse(lookupMimeType(image.path) ?? 'image/jpeg'),
    ));

    var response = await request.send();
    var resBody = await response.stream.bytesToString();
    debugPrint('Search Response: $resBody');
  }

  Future puntchInOut({required Map<String, dynamic> data}) async {
    try {
      final response =
          await _service.postRequest(EndPoint.attendanceInOut, body: data);
      log("Verify OTP Response: $response");
      return response;
    } catch (e) {
      log("Error in verifyOtp: $e");
      return e;
    }
  }
}
