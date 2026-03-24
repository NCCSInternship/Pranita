import '../core/network/api_service.dart';
import '../models/subject_model.dart';

class SubjectService {
  final ApiService _apiService = ApiService();

  Future<List<SubjectModel>> getSubjects() async {
    final response = await _apiService.get('/api/v1/subjects');
    final List<dynamic> data = response['data']['data'];

    return data
        .map((json) => SubjectModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }
}