import '../core/network/api_service.dart';
import '../models/program_type_model.dart';

class ProgramTypeService {
  final ApiService _apiService = ApiService();

  Future<List<ProgramType>> getProgramTypes() async {
    final response = await _apiService.get('/api/program-types');
    final List<dynamic> data = response['data']['data'];
    return data
        .map((json) => ProgramType.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Future<ProgramType> createProgramType(String name, String code) async {
    final response = await _apiService.post(
      '/api/v1/program-types',
      data: {
        'program_type': name,
        'program_type_code': code,
        'status': 1,
      },
    );

    return ProgramType.fromJson(Map<String, dynamic>.from(response['data']));
  }

  Future<ProgramType> updateProgramType(
      int id,
      String name,
      String code,
      bool isActive,
      ) async {
    final response = await _apiService.put(
      '/api/v1/program-types/$id',
      data: {
        'program_type': name,
        'program_type_code': code,
        'status': isActive ? 1 : 0,
      },
    );

    return ProgramType.fromJson(Map<String, dynamic>.from(response['data']));
  }

  Future<void> deleteProgramType(int id) async {
    await _apiService.delete('/api/v1/program-types/$id');
  }
}