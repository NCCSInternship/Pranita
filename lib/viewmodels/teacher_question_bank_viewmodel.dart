import 'package:flutter/material.dart';
import '../models/admin_models.dart';
import '../services/admin_service.dart';

class TeacherQuestionBankViewModel extends ChangeNotifier {
  final AdminService _service = AdminService();
  
  List<QuestionBank> _banks = [];
  List<QuestionBank> get banks => _banks;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // For Filtering
  String? selectedProgramId;
  String? selectedClassId;
  String? selectedSubjectId;

  List<ProgramType> programs = [];
  List<ClassModel> classes = [];
  List<Subject> subjects = [];

  Future<void> loadInitialData() async {
    _isLoading = true;
    notifyListeners();
    
    programs = await _service.getProgramTypes();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> onProgramChanged(String? val) async {
    selectedProgramId = val;
    selectedClassId = null;
    selectedSubjectId = null;
    classes = [];
    subjects = [];
    _banks = [];
    
    if (val != null) {
      final allClasses = await _service.getClasses();
      classes = allClasses.where((c) => c.programTypeId == val).toList();
    }
    notifyListeners();
  }

  Future<void> onClassChanged(String? val) async {
    selectedClassId = val;
    selectedSubjectId = null;
    subjects = [];
    _banks = [];
    
    if (val != null) {
      final allSubjects = await _service.getSubjects();
      subjects = allSubjects.where((s) => s.classId == val).toList();
    }
    notifyListeners();
  }

  Future<void> onSubjectChanged(String? val) async {
    selectedSubjectId = val;
    if (val != null) {
      await loadQuestionBanks();
    } else {
      _banks = [];
      notifyListeners();
    }
  }

  Future<void> loadQuestionBanks() async {
    _isLoading = true;
    notifyListeners();
    
    final allBanks = await _service.getQuestionBanks();
    if (selectedSubjectId != null) {
      _banks = allBanks.where((b) => b.subjectId == selectedSubjectId).toList();
    } else {
      _banks = allBanks;
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveQuestionBank(QuestionBank bank, bool isEdit) async {
    if (isEdit) {
      await _service.updateQuestionBank(bank);
    } else {
      await _service.addQuestionBank(bank);
    }
    await loadQuestionBanks();
  }

  Future<void> deleteQuestionBank(String id) async {
    await _service.deleteQuestionBank(id);
    await loadQuestionBanks();
  }
}
