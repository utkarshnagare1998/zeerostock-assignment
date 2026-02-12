  import 'package:office_book_app/features/exam/model/get_all_results_model.dart';
  import 'package:office_book_app/features/exam/model/get_subject_with_class_model.dart';
  import 'package:office_book_app/utils/networks/end_point.dart';

  import '../../../utils/dependency_locator.dart';
  import '../../../utils/networks/network_service.dart';
  import '../model/get_my_exam_model.dart';

  abstract class IExamRepo {
    Future<GetMyExamModel?> getMyExams(String? clientId);
    Future<GetSubjectWithClassModel?> getSubjectWithClass(
        {String? clientId, Map<String, dynamic>? data});
    Future<List<GetAllResultsModel>?> getAllResults(String? clientId);
    Future<GetSubjectWithClassModel?> getSubjects(
        {String? clientId, Map<String, dynamic>? data});
  }

  class ExamRepo implements IExamRepo {
    static final _instance = ExamRepo._internal();
    ExamRepo._internal();
    factory ExamRepo() => _instance;

    final NetworkService _service = getIt<NetworkService>();

    @override
    Future<GetMyExamModel?> getMyExams(String? clientId) async {
      try {
        final response = await _service
            .getRequest("${EndPoint.getMyExamUrl}$clientId/myown-exams");

        return GetMyExamModel.fromJson(response);
      } catch (e) {
        return null;
      }
    }

    @override
    Future<GetSubjectWithClassModel?> getSubjectWithClass(
        {String? clientId, Map<String, dynamic>? data}) async {
      try {
        final response = await _service.getRequest(
            "${EndPoint.getExamSubjectsResultUrl}$clientId",
            queryParameters: data);

        return GetSubjectWithClassModel.fromJson(response);
      } catch (e) {
        return null;
      }
    }

    @override
    Future<List<GetAllResultsModel>?> getAllResults(String? clientId) async {
      try {
        final response = await _service.getRequest(
          "${EndPoint.getExamSubjectsResultUrl}$clientId/all-results",
        );
        
        return (response as List).map((x) => GetAllResultsModel.fromJson(x)).toList();
      } catch (e) {
        return null;
      }
    }

    @override
    Future<GetSubjectWithClassModel?> getSubjects(
        {String? clientId, Map<String, dynamic>? data}) async {
      try {
        final response = await _service.getRequest(
            "${EndPoint.getExamSubjectsResultUrl}$clientId",
            queryParameters: data);

        return GetSubjectWithClassModel.fromJson(response);
      } catch (e) {
        return null;
      }
    }
  }
