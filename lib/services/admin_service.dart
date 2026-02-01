import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/admin_models.dart';

class AdminService {
  static final AdminService _instance = AdminService._internal();
  factory AdminService() => _instance;
  AdminService._internal() {
    _init();
  }

  SharedPreferences? _prefs;
  bool _isInitialized = false;

  // Data lists
  List<ProgramType> _programTypes = [];
  List<ClassModel> _classes = [];
  List<Subject> _subjects = [];
  List<Exercise> _exercises = [];
  List<QuestionBank> _questionBanks = [];
  List<Question> _questions = [];
  List<Exam> _exams = [];
  List<StudentAttempt> _attempts = [];

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadFromDisk();
    _isInitialized = true;
  }

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) await _init();
  }

  // --- Persistence Logic ---

  Future<void> _loadFromDisk() async {
    if (_prefs == null) return;

    _programTypes = _loadList('program_types', (map) => ProgramType.fromJson(map));
    _classes = _loadList('classes', (map) => ClassModel.fromJson(map));
    _subjects = _loadList('subjects', (map) => Subject.fromJson(map));
    _exercises = _loadList('exercises', (map) => Exercise.fromJson(map));
    _questionBanks = _loadList('question_banks', (map) => QuestionBank.fromJson(map));
    _questions = _loadList('questions', (map) => Question.fromJson(map));
    _exams = _loadList('exams', (map) => Exam.fromJson(map));
    _attempts = _loadList('attempts', (map) => StudentAttempt.fromJson(map));

    // ALWAYS ensure dummy data exists if the fundamental lists are empty
    // This fixes issues where the app was initialized before seed logic was added
    if (_programTypes.isEmpty) {
      _programTypes = [
        ProgramType(id: '1', name: 'Academic', code: 'PROG01', status: 'Active'),
        ProgramType(id: '2', name: 'Professional', code: 'PROG02', status: 'Active'),
      ];
    }
    if (_classes.isEmpty) {
      _classes = [
        ClassModel(id: '1', name: 'Grade 10', longName: 'Tenth Grade', shortName: '10th', orderCode: '1', status: 'Active', programTypeId: '1'),
        ClassModel(id: '2', name: 'Grade 12', longName: 'Twelfth Grade', shortName: '12th', orderCode: '2', status: 'Active', programTypeId: '1'),
        ClassModel(id: '3', name: 'B.Tech', longName: 'Bachelor of Technology', shortName: 'B.Tech', orderCode: '3', status: 'Active', programTypeId: '2'),
      ];
    }
    if (_subjects.isEmpty) {
      _subjects = [
        Subject(id: '1', name: 'Mathematics', code: 'MATH101', orderCode: '1', status: 'Active', classId: '1'),
        Subject(id: '2', name: 'Physics', code: 'PHYS101', orderCode: '2', status: 'Active', classId: '1'),
        Subject(id: '3', name: 'Chemistry', code: 'CHEM101', orderCode: '3', status: 'Active', classId: '1'),
        Subject(id: '4', name: 'Advanced Math', code: 'MATH121', orderCode: '1', status: 'Active', classId: '2'),
        Subject(id: '5', name: 'Quantum Physics', code: 'PHYS121', orderCode: '2', status: 'Active', classId: '2'),
        Subject(id: '6', name: 'Computer Science', code: 'CS101', orderCode: '1', status: 'Active', classId: '3'),
      ];
    }
    await _saveToDisk();
  }

  List<T> _loadList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final String? jsonStr = _prefs!.getString(key);
    if (jsonStr == null) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list.map((item) => fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> _saveToDisk() async {
    if (_prefs == null) return;
    await _prefs!.setString('program_types', jsonEncode(_programTypes.map((e) => e.toJson()).toList()));
    await _prefs!.setString('classes', jsonEncode(_classes.map((e) => e.toJson()).toList()));
    await _prefs!.setString('subjects', jsonEncode(_subjects.map((e) => e.toJson()).toList()));
    await _prefs!.setString('exercises', jsonEncode(_exercises.map((e) => e.toJson()).toList()));
    await _prefs!.setString('question_banks', jsonEncode(_questionBanks.map((e) => e.toJson()).toList()));
    await _prefs!.setString('questions', jsonEncode(_questions.map((e) => e.toJson()).toList()));
    await _prefs!.setString('exams', jsonEncode(_exams.map((e) => e.toJson()).toList()));
    await _prefs!.setString('attempts', jsonEncode(_attempts.map((e) => e.toJson()).toList()));
  }

  // --- API Methods ---

  Future<List<ProgramType>> getProgramTypes() async { await _ensureInitialized(); return _programTypes; }
  Future<void> addProgramType(ProgramType item) async { _programTypes.add(item); await _saveToDisk(); }
  Future<void> updateProgramType(ProgramType item) async {
    int idx = _programTypes.indexWhere((it) => it.id == item.id);
    if (idx != -1) { _programTypes[idx] = item; await _saveToDisk(); }
  }
  Future<void> deleteProgramType(String id) async { _programTypes.removeWhere((it) => it.id == id); await _saveToDisk(); }

  // --- Classes ---
  Future<List<ClassModel>> getClasses() async { await _ensureInitialized(); return _classes; }
  Future<void> addClass(ClassModel item) async { _classes.add(item); await _saveToDisk(); }
  Future<void> updateClass(ClassModel item) async {
    int idx = _classes.indexWhere((it) => it.id == item.id);
    if (idx != -1) { _classes[idx] = item; await _saveToDisk(); }
  }
  Future<void> deleteClass(String id) async { _classes.removeWhere((it) => it.id == id); await _saveToDisk(); }

  // --- Subjects ---
  Future<List<Subject>> getSubjects() async { await _ensureInitialized(); return _subjects; }
  Future<void> addSubject(Subject item) async { _subjects.add(item); await _saveToDisk(); }
  Future<void> updateSubject(Subject item) async {
    int idx = _subjects.indexWhere((it) => it.id == item.id);
    if (idx != -1) { _subjects[idx] = item; await _saveToDisk(); }
  }
  Future<void> deleteSubject(String id) async { _subjects.removeWhere((it) => it.id == id); await _saveToDisk(); }

  // --- Exercises ---
  Future<List<Exercise>> getExercises() async { await _ensureInitialized(); return _exercises; }
  Future<List<Exercise>> getExercisesBySubject(String subjectId) async {
    await _ensureInitialized();
    return _exercises.where((e) => e.subjectId == subjectId).toList();
  }
  Future<void> addExercise(Exercise item) async { _exercises.add(item); await _saveToDisk(); }
  Future<void> updateExercise(Exercise item) async {
    int idx = _exercises.indexWhere((it) => it.id == item.id);
    if (idx != -1) { _exercises[idx] = item; await _saveToDisk(); }
  }
  Future<void> deleteExercise(String id) async { _exercises.removeWhere((it) => it.id == id); await _saveToDisk(); }

  // --- Question Banks ---
  Future<List<QuestionBank>> getQuestionBanks() async { await _ensureInitialized(); return _questionBanks; }
  Future<void> addQuestionBank(QuestionBank item) async { await _ensureInitialized(); _questionBanks.add(item); await _saveToDisk(); }
  Future<void> updateQuestionBank(QuestionBank item) async {
    await _ensureInitialized();
    int idx = _questionBanks.indexWhere((it) => it.id == item.id);
    if (idx != -1) { _questionBanks[idx] = item; await _saveToDisk(); }
  }
  Future<void> deleteQuestionBank(String id) async {
    await _ensureInitialized();
    _questionBanks.removeWhere((it) => it.id == id);
    _questions.removeWhere((q) => q.questionBankId == id);
    await _saveToDisk();
  }

  // --- Questions ---
  Future<List<Question>> getQuestionsByBank(String bankId) async {
    await _ensureInitialized();
    return _questions.where((q) => q.questionBankId == bankId).toList();
  }
  Future<void> addQuestion(Question q) async { await _ensureInitialized(); _questions.add(q); await _saveToDisk(); }
  Future<void> updateQuestion(Question q) async {
    await _ensureInitialized();
    int idx = _questions.indexWhere((it) => it.id == q.id);
    if (idx != -1) { _questions[idx] = q; await _saveToDisk(); }
  }
  Future<void> deleteQuestion(String id) async { await _ensureInitialized(); _questions.removeWhere((it) => it.id == id); await _saveToDisk(); }

  // --- Exams ---
  Future<List<Exam>> getExams({String? status}) async {
    await _ensureInitialized();
    if (status != null) { return _exams.where((e) => e.status == status).toList(); }
    return _exams;
  }
  Future<void> saveExam(Exam exam) async {
    await _ensureInitialized();
    int idx = _exams.indexWhere((e) => e.id == exam.id);
    if (idx != -1) { _exams[idx] = exam; } else { _exams.add(exam); }
    await _saveToDisk();
  }
  Future<void> deleteExam(String id) async { await _ensureInitialized(); _exams.removeWhere((e) => e.id == id); await _saveToDisk(); }

  // --- Student Attempts ---
  Future<void> submitAttempt(StudentAttempt attempt) async { await _ensureInitialized(); _attempts.add(attempt); await _saveToDisk(); }
  Future<List<StudentAttempt>> getAttemptsByStudent(String email) async {
    await _ensureInitialized();
    return _attempts.where((a) => a.studentEmail == email).toList();
  }

  Future<void> toggleQuestionBankStatus(String id) async {
    await _ensureInitialized();
    final index = _questionBanks.indexWhere((b) => b.id == id);
    if (index != -1) {
      final bank = _questionBanks[index];
      _questionBanks[index] = QuestionBank(
        id: bank.id,
        title: bank.title,
        year: bank.year,
        institution: bank.institution,
        board: bank.board,
        description: bank.description,
        status: bank.status == 'Active' ? 'Inactive' : 'Active',
        programTypeId: bank.programTypeId,
        classId: bank.classId,
        subjectId: bank.subjectId,
        createdBy: bank.createdBy,
        updatedBy: 'admin',
      );
      await _saveToDisk();
    }
  }
}
