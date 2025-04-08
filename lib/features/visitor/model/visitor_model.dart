class VisitorModel {
  final String id;
  final String name;
  final String role;
  final String visitDate;
  final String visitTime;
  final String location;
  final String imageUrl;
  bool isApproved;
  final String status;

  VisitorModel({
    required this.id,
    required this.name,
    required this.role,
    required this.visitDate,
    required this.visitTime,
    required this.location,
    required this.imageUrl,
    this.isApproved = false,
    required this.status,
  });
}