import '../core/network/api_service.dart';
import '../models/class_model.dart';

class ClassService {
  final ApiService _apiService = ApiService();

  Future<List<ClassModel>> getClasses({String? search}) async {
    final endpoint = search != null && search.isNotEmpty
        ? '/api/v1/classes?search=$search'
        : '/api/v1/classes';

    final response = await _apiService.get(endpoint);
    final List<dynamic> data = response['data']['data'];

    return data
        .map((json) => ClassModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }
}