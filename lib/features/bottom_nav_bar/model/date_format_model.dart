// To parse this JSON data, do
//
//     final dateFormatDeviceCheck = dateFormatDeviceCheckFromJson(jsonString);

import 'dart:convert';

DateFormatDeviceCheck dateFormatDeviceCheckFromJson(String str) => DateFormatDeviceCheck.fromJson(json.decode(str));

String dateFormatDeviceCheckToJson(DateFormatDeviceCheck data) => json.encode(data.toJson());

class DateFormatDeviceCheck {
    String? message;

    DateFormatDeviceCheck({
        this.message,
    });

    factory DateFormatDeviceCheck.fromJson(Map<String, dynamic> json) => DateFormatDeviceCheck(
        message: json["message"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
    };
}
