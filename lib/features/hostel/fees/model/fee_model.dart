import 'package:office_book_app/features/hostel/fees/model/fees_model_int.dart';

class FeeModel {
  final String title;
  final String total;
  final String paid;
  final String remaining;
  final List<Installment> installments;
  final String? templateId; // Add this

  FeeModel({
    required this.title,
    required this.total,
    required this.paid,
    required this.remaining,
    required this.installments,
    this.templateId, // Add this
  });
}
