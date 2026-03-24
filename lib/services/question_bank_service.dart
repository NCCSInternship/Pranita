import '../core/network/api_service.dart';
import '../models/question_bank_model.dart';

class QuestionBankService {
  final ApiService _apiService = ApiService();

  Future<List<QuestionBankModel>> getQuestionBanks() async {
    final response = await _apiService.get('/api/question-banks');
    final List<dynamic> data = response['data']['data'];

    return data
        .map((json) => QuestionBankModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Future<QuestionBankModel> updateQuestionBank(
      int id,
      Map<String, dynamic> payload,
      ) async {
    final response = await _apiService.put(
      '/api/question-banks/$id',
      data: payload,
    );

    final data = response['data'];

    if (data is Map<String, dynamic>) {
      return QuestionBankModel.fromJson(data);
    }

    throw ApiException('Invalid question bank update response.');
  }
}