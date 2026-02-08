import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/admin_models.dart';
import '../models/mcq_option_model.dart';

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

    // Seed default data if empty
    if (_programTypes.isEmpty) {
      _programTypes = [
        ProgramType(id: '1', name: 'Primary', code: 'PROG01', status: 'Active'),
        ProgramType(id: '2', name: 'Secondary', code: 'PROG02', status: 'Active'),
      ];
    }
    if (_classes.isEmpty) {
      _classes = [
        ClassModel(id: '1', name: 'Grade 7', longName: 'Seventh Grade', shortName: '7th', orderCode: '1', status: 'Active', programTypeId: '1'),
        ClassModel(id: '2', name: 'Grade 10', longName: 'Tenth Grade', shortName: '10th', orderCode: '2', status: 'Active', programTypeId: '1'),
        ClassModel(id: '3', name: 'Grade 9', longName: 'Ninth Grade', shortName: '9th', orderCode: '3', status: 'Active', programTypeId: '2'),
      ];
    }
    if (_subjects.isEmpty) {
      _subjects = [
        Subject(id: '1', name: 'Mathematics', code: 'MATH101', orderCode: '1', status: 'Active', classId: '1'),
        Subject(id: '2', name: 'Physics', code: 'PHYS101', orderCode: '2', status: 'Active', classId: '1'),
        Subject(id: '3', name: 'Mathematics', code: 'MATH102', orderCode: '1', status: 'Active', classId: '2'),
      ];
    }
    
    if (_exercises.isEmpty) {
      _exercises = [
        Exercise(id: 'e1', name: 'Chapter 1 Quiz', orderCode: '1', description: 'Basic Quiz', status: 'Active', subjectId: '1', createdBy: 'admin'),
        Exercise(id: 'e2', name: 'Midterm Practice', orderCode: '2', description: 'Midterm Prep', status: 'Active', subjectId: '1', createdBy: 'admin'),
        Exercise(id: 'e3', name: 'Final Revision', orderCode: '3', description: 'Final Prep', status: 'Active', subjectId: '3', createdBy: 'admin'),
      ];
    }

    // Default Published Exams for Students if none exists
    if (_exams.where((e) => e.status == 'Published').isEmpty) {
      // 1. Mathematics Exam
      final mathBankId = 'dbank_math_1';
      _questionBanks.add(QuestionBank(
        id: mathBankId, title: 'Mathematics Questions', year: '2024', programType: 'Academic', classGrade: 'Grade 10', subject: 'Mathematics',
        institution: 'Exam Portal', board: 'National', status: 'Active', subjectId: '1', classId: '1', programTypeId: '1', createdBy: 'admin',
      ));

      _questions.addAll([
        Question(id: 'mq1', type: 'mcq', text: 'What is 5 + 7?', marks: 1, difficulty: 'Easy', status: 'Active', questionBankId: mathBankId, subjectId: '1', classId: '1', createdBy: 'admin', options: [
          MCQOption(id: 'mo1', text: '10', isCorrect: false, orderCode: '1', status: 'Active'),
          MCQOption(id: 'mo2', text: '12', isCorrect: true, orderCode: '2', status: 'Active'),
          MCQOption(id: 'mo3', text: '15', isCorrect: false, orderCode: '3', status: 'Active'),
          MCQOption(id: 'mo4', text: '13', isCorrect: false, orderCode: '4', status: 'Active'),
        ]),
        Question(id: 'mq2', type: 'mcq', text: 'What is the square root of 64?', marks: 1, difficulty: 'Easy', status: 'Active', questionBankId: mathBankId, subjectId: '1', classId: '1', createdBy: 'admin', options: [
          MCQOption(id: 'mo5', text: '6', isCorrect: false, orderCode: '1', status: 'Active'),
          MCQOption(id: 'mo6', text: '7', isCorrect: false, orderCode: '2', status: 'Active'),
          MCQOption(id: 'mo7', text: '8', isCorrect: true, orderCode: '3', status: 'Active'),
          MCQOption(id: 'mo8', text: '9', isCorrect: false, orderCode: '4', status: 'Active'),
        ]),
        Question(id: 'mq3', type: 'mcq', text: 'Solve for x: 2x - 4 = 10', marks: 1, difficulty: 'Medium', status: 'Active', questionBankId: mathBankId, subjectId: '1', classId: '1', createdBy: 'admin', options: [
          MCQOption(id: 'mo9', text: '5', isCorrect: false, orderCode: '1', status: 'Active'),
          MCQOption(id: 'mo10', text: '6', isCorrect: false, orderCode: '2', status: 'Active'),
          MCQOption(id: 'mo11', text: '7', isCorrect: true, orderCode: '3', status: 'Active'),
          MCQOption(id: 'mo12', text: '8', isCorrect: false, orderCode: '4', status: 'Active'),
        ]),
        Question(id: 'mq4', type: 'subjective', text: 'Explain the Pythagorean theorem.', marks: 5, difficulty: 'Medium', status: 'Active', questionBankId: mathBankId, subjectId: '1', classId: '1', createdBy: 'admin', options: []),
        Question(id: 'mq5', type: 'mcq', text: 'What is 15% of 200?', marks: 1, difficulty: 'Medium', status: 'Active', questionBankId: mathBankId, subjectId: '1', classId: '1', createdBy: 'admin', options: [
          MCQOption(id: 'mo13', text: '20', isCorrect: false, orderCode: '1', status: 'Active'),
          MCQOption(id: 'mo14', text: '30', isCorrect: true, orderCode: '2', status: 'Active'),
          MCQOption(id: 'mo15', text: '40', isCorrect: false, orderCode: '3', status: 'Active'),
          MCQOption(id: 'mo16', text: '50', isCorrect: false, orderCode: '4', status: 'Active'),
        ]),
        Question(id: 'mq6', type: 'subjective', text: 'What are prime numbers? Give examples.', marks: 5, difficulty: 'Easy', status: 'Active', questionBankId: mathBankId, subjectId: '1', classId: '1', createdBy: 'admin', options: []),
      ]);

      _exams.add(Exam(
        id: 'exam_math_1', name: 'Introduction to Math', subjectId: '1', classId: '1', programTypeId: '1', questionBankId: mathBankId, durationMinutes: 30, totalMarks: 14.0, status: 'Published', createdBy: 'admin',
      ));

      // 2. Physics Exam
      final physBankId = 'dbank_phys_1';
      _questionBanks.add(QuestionBank(
        id: physBankId, title: 'Physics Fundamentals', year: '2024', programType: 'Academic', classGrade: 'Grade 7', subject: 'Physics',
        institution: 'Exam Portal', board: 'National', status: 'Active', subjectId: '2', classId: '1', programTypeId: '1', createdBy: 'admin',
      ));

      _questions.addAll([
        Question(id: 'pq1', type: 'mcq', text: 'What is the SI unit of force?', marks: 1, difficulty: 'Easy', status: 'Active', questionBankId: physBankId, subjectId: '2', classId: '1', createdBy: 'admin', options: [
          MCQOption(id: 'po1', text: 'Joule', isCorrect: false, orderCode: '1', status: 'Active'),
          MCQOption(id: 'po2', text: 'Newton', isCorrect: true, orderCode: '2', status: 'Active'),
          MCQOption(id: 'po3', text: 'Watt', isCorrect: false, orderCode: '3', status: 'Active'),
          MCQOption(id: 'po4', text: 'Pascal', isCorrect: false, orderCode: '4', status: 'Active'),
        ]),
        Question(id: 'pq2', type: 'mcq', text: 'Speed is equal to:', marks: 1, difficulty: 'Easy', status: 'Active', questionBankId: physBankId, subjectId: '2', classId: '1', createdBy: 'admin', options: [
          MCQOption(id: 'po5', text: 'Distance / Time', isCorrect: true, orderCode: '1', status: 'Active'),
          MCQOption(id: 'po6', text: 'Distance * Time', isCorrect: false, orderCode: '2', status: 'Active'),
          MCQOption(id: 'po7', text: 'Time / Distance', isCorrect: false, orderCode: '3', status: 'Active'),
          MCQOption(id: 'po8', text: 'None of the above', isCorrect: false, orderCode: '4', status: 'Active'),
        ]),
        Question(id: 'pq3', type: 'subjective', text: 'Define Newton\'s First Law of Motion.', marks: 5, difficulty: 'Medium', status: 'Active', questionBankId: physBankId, subjectId: '2', classId: '1', createdBy: 'admin', options: []),
        Question(id: 'pq4', type: 'mcq', text: 'Which of these is a scalar quantity?', marks: 1, difficulty: 'Medium', status: 'Active', questionBankId: physBankId, subjectId: '2', classId: '1', createdBy: 'admin', options: [
          MCQOption(id: 'po9', text: 'Velocity', isCorrect: false, orderCode: '1', status: 'Active'),
          MCQOption(id: 'po10', text: 'Force', isCorrect: false, orderCode: '2', status: 'Active'),
          MCQOption(id: 'po11', text: 'Mass', isCorrect: true, orderCode: '3', status: 'Active'),
          MCQOption(id: 'po12', text: 'Acceleration', isCorrect: false, orderCode: '4', status: 'Active'),
        ]),
        Question(id: 'pq5', type: 'mcq', text: 'The value of g on Earth is approx:', marks: 1, difficulty: 'Easy', status: 'Active', questionBankId: physBankId, subjectId: '2', classId: '1', createdBy: 'admin', options: [
          MCQOption(id: 'po13', text: '8.9 m/s²', isCorrect: false, orderCode: '1', status: 'Active'),
          MCQOption(id: 'po14', text: '9.8 m/s²', isCorrect: true, orderCode: '2', status: 'Active'),
          MCQOption(id: 'po15', text: '10.5 m/s²', isCorrect: false, orderCode: '3', status: 'Active'),
          MCQOption(id: 'po16', text: '12.0 m/s²', isCorrect: false, orderCode: '4', status: 'Active'),
        ]),
        Question(id: 'pq6', type: 'subjective', text: 'Explain the difference between mass and weight.', marks: 5, difficulty: 'Medium', status: 'Active', questionBankId: physBankId, subjectId: '2', classId: '1', createdBy: 'admin', options: []),
      ]);

      _exams.add(Exam(
        id: 'exam_phys_1', name: 'Physics Basics', subjectId: '2', classId: '1', programTypeId: '1', questionBankId: physBankId, durationMinutes: 45, totalMarks: 14.0, status: 'Published', createdBy: 'admin',
      ));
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
  Future<List<ClassModel>> getClasses() async { await _ensureInitialized(); return _classes; }
  Future<List<Subject>> getSubjects() async { await _ensureInitialized(); return _subjects; }
  Future<List<QuestionBank>> getQuestionBanks() async { await _ensureInitialized(); return _questionBanks; }
  
  // Exercises CRUD
  Future<List<Exercise>> getExercises() async { await _ensureInitialized(); return _exercises; }

  Future<void> addExercise(Exercise item) async { await _ensureInitialized(); _exercises.add(item); await _saveToDisk(); }
  Future<void> updateExercise(Exercise item) async {
    await _ensureInitialized();
    int idx = _exercises.indexWhere((it) => it.id == item.id);
    if (idx != -1) { _exercises[idx] = item; await _saveToDisk(); }
  }
  Future<void> deleteExercise(String id) async { await _ensureInitialized(); _exercises.removeWhere((it) => it.id == id); await _saveToDisk(); }

  // ProgramType CRUD
  Future<void> addProgramType(ProgramType item) async { await _ensureInitialized(); _programTypes.add(item); await _saveToDisk(); }
  Future<void> updateProgramType(ProgramType item) async {
    await _ensureInitialized();
    int idx = _programTypes.indexWhere((it) => it.id == item.id);
    if (idx != -1) { _programTypes[idx] = item; await _saveToDisk(); }
  }
  Future<void> deleteProgramType(String id) async { await _ensureInitialized(); _programTypes.removeWhere((it) => it.id == id); await _saveToDisk(); }

  // ClassModel CRUD
  Future<void> addClass(ClassModel item) async { await _ensureInitialized(); _classes.add(item); await _saveToDisk(); }
  Future<void> updateClass(ClassModel item) async {
    await _ensureInitialized();
    int idx = _classes.indexWhere((it) => it.id == item.id);
    if (idx != -1) { _classes[idx] = item; await _saveToDisk(); }
  }
  Future<void> deleteClass(String id) async { await _ensureInitialized(); _classes.removeWhere((it) => it.id == id); await _saveToDisk(); }

  // Subject CRUD
  Future<void> addSubject(Subject item) async { await _ensureInitialized(); _subjects.add(item); await _saveToDisk(); }
  Future<void> updateSubject(Subject item) async {
    await _ensureInitialized();
    int idx = _subjects.indexWhere((it) => it.id == item.id);
    if (idx != -1) { _subjects[idx] = item; await _saveToDisk(); }
  }
  Future<void> deleteSubject(String id) async { await _ensureInitialized(); _subjects.removeWhere((it) => it.id == id); await _saveToDisk(); }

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

  /// Toggle the status of a question bank between 'Active' and 'Inactive'.
  Future<void> toggleQuestionBankStatus(String id) async {
    await _ensureInitialized();
    final idx = _questionBanks.indexWhere((b) => b.id == id);
    if (idx == -1) throw Exception('Question bank not found');
    final bank = _questionBanks[idx];
    final newStatus = (bank.status == 'Active' || bank.status == 'Published') ? 'Inactive' : 'Active';
    final updated = QuestionBank(
      id: bank.id,
      title: bank.title,
      year: bank.year,
      programType: bank.programType,
      classGrade: bank.classGrade,
      subject: bank.subject,
      institution: bank.institution,
      board: bank.board,
      description: bank.description,
      status: newStatus,
      subjectId: bank.subjectId,
      classId: bank.classId,
      programTypeId: bank.programTypeId,
      createdBy: bank.createdBy,
      questions: bank.questions,
    );
    _questionBanks[idx] = updated;
    await _saveToDisk();
  }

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

  Future<void> submitAttempt(StudentAttempt attempt) async { await _ensureInitialized(); _attempts.add(attempt); await _saveToDisk(); }
  Future<List<StudentAttempt>> getAttemptsByStudent(String email) async {
    await _ensureInitialized();
    return _attempts.where((a) => a.studentEmail == email).toList();
  }
}
