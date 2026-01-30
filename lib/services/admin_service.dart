import '../models/admin_models.dart';

class AdminService {
  static final AdminService _instance = AdminService._internal();
  factory AdminService() => _instance;
  AdminService._internal();

  // Simulated Database
  final List<ProgramType> _programTypes = [
    ProgramType(id: '1', name: 'Academic', code: 'PROG01', status: 'Active'),
    ProgramType(id: '2', name: 'Professional', code: 'PROG02', status: 'Active'),
  ];

  final List<ClassModel> _classes = [
    ClassModel(id: '1', name: 'Grade 10', longName: 'Tenth Grade', shortName: '10th', orderCode: '1', status: 'Active', programTypeId: '1'),
    ClassModel(id: '2', name: 'Grade 12', longName: 'Twelfth Grade', shortName: '12th', orderCode: '2', status: 'Active', programTypeId: '1'),
  ];

  final List<Subject> _subjects = [
    Subject(id: '1', name: 'Mathematics', code: 'MATH101', orderCode: '1', status: 'Active', classId: '1'),
    Subject(id: '2', name: 'Physics', code: 'PHYS101', orderCode: '2', status: 'Active', classId: '1'),
  ];

  final List<Exercise> _exercises = [
    Exercise(id: '1', name: 'Algebra Basics', orderCode: '1', description: 'Basic algebra', status: 'Active', subjectId: '1', createdBy: 'admin'),
  ];

  final List<QuestionBank> _questionBanks = [];
  final List<Question> _questions = [];
  final List<Exam> _exams = [];
  final List<StudentAttempt> _attempts = [];

  // --- Program Types ---
  Future<List<ProgramType>> getProgramTypes() async => _programTypes;
  Future<void> addProgramType(ProgramType item) async => _programTypes.add(item);
  Future<void> updateProgramType(ProgramType item) async {
    int idx = _programTypes.indexWhere((it) => it.id == item.id);
    if (idx != -1) _programTypes[idx] = item;
  }
  Future<void> deleteProgramType(String id) async => _programTypes.removeWhere((it) => it.id == id);

  // --- Classes ---
  Future<List<ClassModel>> getClasses() async => _classes;
  Future<void> addClass(ClassModel item) async => _classes.add(item);
  Future<void> updateClass(ClassModel item) async {
    int idx = _classes.indexWhere((it) => it.id == item.id);
    if (idx != -1) _classes[idx] = item;
  }
  Future<void> deleteClass(String id) async => _classes.removeWhere((it) => it.id == id);

  // --- Subjects ---
  Future<List<Subject>> getSubjects() async => _subjects;
  Future<void> addSubject(Subject item) async => _subjects.add(item);
  Future<void> updateSubject(Subject item) async {
    int idx = _subjects.indexWhere((it) => it.id == item.id);
    if (idx != -1) _subjects[idx] = item;
  }
  Future<void> deleteSubject(String id) async => _subjects.removeWhere((it) => it.id == id);

  // --- Exercises ---
  Future<List<Exercise>> getExercises() async => _exercises;
  Future<List<Exercise>> getExercisesBySubject(String subjectId) async {
    return _exercises.where((e) => e.subjectId == subjectId).toList();
  }
  Future<void> addExercise(Exercise item) async => _exercises.add(item);
  Future<void> updateExercise(Exercise item) async {
    int idx = _exercises.indexWhere((it) => it.id == item.id);
    if (idx != -1) _exercises[idx] = item;
  }
  Future<void> deleteExercise(String id) async => _exercises.removeWhere((it) => it.id == id);

  // --- Question Banks ---
  Future<List<QuestionBank>> getQuestionBanks() async => _questionBanks;
  Future<void> addQuestionBank(QuestionBank item) async => _questionBanks.add(item);
  Future<void> updateQuestionBank(QuestionBank item) async {
    int idx = _questionBanks.indexWhere((it) => it.id == item.id);
    if (idx != -1) _questionBanks[idx] = item;
  }
  Future<void> deleteQuestionBank(String id) async {
    _questionBanks.removeWhere((it) => it.id == id);
    _questions.removeWhere((q) => q.questionBankId == id);
  }
  Future<void> toggleQuestionBankStatus(String id) async {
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
    }
  }

  // --- Questions ---
  Future<List<Question>> getQuestionsByBank(String bankId) async {
    return _questions.where((q) => q.questionBankId == bankId).toList();
  }
  Future<void> addQuestion(Question q) async => _questions.add(q);
  Future<void> updateQuestion(Question q) async {
    int idx = _questions.indexWhere((it) => it.id == q.id);
    if (idx != -1) _questions[idx] = q;
  }
  Future<void> deleteQuestion(String id) async => _questions.removeWhere((it) => it.id == id);

  // --- Exams ---
  Future<List<Exam>> getExams({String? status}) async {
    if (status != null) {
      return _exams.where((e) => e.status == status).toList();
    }
    return _exams;
  }
  Future<void> saveExam(Exam exam) async {
    int idx = _exams.indexWhere((e) => e.id == exam.id);
    if (idx != -1) {
      _exams[idx] = exam;
    } else {
      _exams.add(exam);
    }
  }
  Future<void> deleteExam(String id) async => _exams.removeWhere((e) => e.id == id);

  // --- Student Attempts ---
  Future<void> submitAttempt(StudentAttempt attempt) async => _attempts.add(attempt);
  Future<List<StudentAttempt>> getAttemptsByStudent(String email) async {
    return _attempts.where((a) => a.studentEmail == email).toList();
  }
}
