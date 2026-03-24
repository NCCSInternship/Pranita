import '../models/admin_models.dart';
import '../models/mcq_option_model.dart';

class AdminService {
  // Singleton pattern
  static final AdminService _instance = AdminService._internal();
  factory AdminService() => _instance;
  AdminService._internal() {
    // Link questions to banks during initialization
    for (var bank in _mockBanks) {
      bank.questions = _mockQuestions[bank.id] ?? [];
    }
  }

  // MOCK DATA
  final List<ProgramType> _mockProgramTypes = [
    ProgramType(id: '1', name: 'Primary', code: 'PRI', status: 'Active'),
    ProgramType(id: '2', name: 'Secondary', code: 'SEC', status: 'Active'),
    ProgramType(id: '3', name: '+2', code: 'PL2', status: 'Active'),
    ProgramType(id: '4', name: 'Bachelors', code: 'BCH', status: 'Active'),
  ];

  final List<ClassModel> _mockClasses = [
    // Primary: 1 to 7
    ClassModel(
      id: '101',
      name: 'Class 1',
      longName: 'Class 1',
      shortName: '1',
      orderCode: '1',
      status: 'Active',
      programTypeId: '1',
    ),
    ClassModel(
      id: '102',
      name: 'Class 2',
      longName: 'Class 2',
      shortName: '2',
      orderCode: '2',
      status: 'Active',
      programTypeId: '1',
    ),
    ClassModel(
      id: '103',
      name: 'Class 3',
      longName: 'Class 3',
      shortName: '3',
      orderCode: '3',
      status: 'Active',
      programTypeId: '1',
    ),
    ClassModel(
      id: '104',
      name: 'Class 4',
      longName: 'Class 4',
      shortName: '4',
      orderCode: '4',
      status: 'Active',
      programTypeId: '1',
    ),
    ClassModel(
      id: '105',
      name: 'Class 5',
      longName: 'Class 5',
      shortName: '5',
      orderCode: '5',
      status: 'Active',
      programTypeId: '1',
    ),
    ClassModel(
      id: '106',
      name: 'Class 6',
      longName: 'Class 6',
      shortName: '6',
      orderCode: '6',
      status: 'Active',
      programTypeId: '1',
    ),
    ClassModel(
      id: '107',
      name: 'Class 7',
      longName: 'Class 7',
      shortName: '7',
      orderCode: '7',
      status: 'Active',
      programTypeId: '1',
    ),

    // Secondary: 8 to 10
    ClassModel(
      id: '201',
      name: 'Class 8',
      longName: 'Class 8',
      shortName: '8',
      orderCode: '8',
      status: 'Active',
      programTypeId: '2',
    ),
    ClassModel(
      id: '202',
      name: 'Class 9',
      longName: 'Class 9',
      shortName: '9',
      orderCode: '9',
      status: 'Active',
      programTypeId: '2',
    ),
    ClassModel(
      id: '203',
      name: 'Class 10',
      longName: 'Class 10',
      shortName: '10',
      orderCode: '10',
      status: 'Active',
      programTypeId: '2',
    ),

    // +2: 11, 12
    ClassModel(
      id: '301',
      name: 'Class 11',
      longName: 'Class 11',
      shortName: '11',
      orderCode: '11',
      status: 'Active',
      programTypeId: '3',
    ),
    ClassModel(
      id: '302',
      name: 'Class 12',
      longName: 'Class 12',
      shortName: '12',
      orderCode: '12',
      status: 'Active',
      programTypeId: '3',
    ),

    // Bachelors: 1st to 8th semester
    ClassModel(
      id: '401',
      name: '1st Semester',
      longName: '1st Semester',
      shortName: 'Sem 1',
      orderCode: '1',
      status: 'Active',
      programTypeId: '4',
    ),
    ClassModel(
      id: '402',
      name: '2nd Semester',
      longName: '2nd Semester',
      shortName: 'Sem 2',
      orderCode: '2',
      status: 'Active',
      programTypeId: '4',
    ),
    ClassModel(
      id: '403',
      name: '3rd Semester',
      longName: '3rd Semester',
      shortName: 'Sem 3',
      orderCode: '3',
      status: 'Active',
      programTypeId: '4',
    ),
    ClassModel(
      id: '404',
      name: '4th Semester',
      longName: '4th Semester',
      shortName: 'Sem 4',
      orderCode: '4',
      status: 'Active',
      programTypeId: '4',
    ),
    ClassModel(
      id: '405',
      name: '5th Semester',
      longName: '5th Semester',
      shortName: 'Sem 5',
      orderCode: '5',
      status: 'Active',
      programTypeId: '4',
    ),
    ClassModel(
      id: '406',
      name: '6th Semester',
      longName: '6th Semester',
      shortName: 'Sem 6',
      orderCode: '6',
      status: 'Active',
      programTypeId: '4',
    ),
    ClassModel(
      id: '407',
      name: '7th Semester',
      longName: '7th Semester',
      shortName: 'Sem 7',
      orderCode: '7',
      status: 'Active',
      programTypeId: '4',
    ),
    ClassModel(
      id: '408',
      name: '8th Semester',
      longName: '8th Semester',
      shortName: 'Sem 8',
      orderCode: '8',
      status: 'Active',
      programTypeId: '4',
    ),
  ];

  final List<Subject> _mockSubjects = [
    // Class 1
    Subject(
      id: 's101_1',
      name: 'Mathematics',
      code: 'MTH1',
      orderCode: '1',
      status: 'Active',
      classId: '101',
    ),
    Subject(
      id: 's101_2',
      name: 'English',
      code: 'ENG1',
      orderCode: '2',
      status: 'Active',
      classId: '101',
    ),
    Subject(
      id: 's101_3',
      name: 'Science',
      code: 'SCI1',
      orderCode: '3',
      status: 'Active',
      classId: '101',
    ),

    // Class 10
    Subject(
      id: 's1',
      name: 'Mathematics',
      code: 'MTH',
      orderCode: '1',
      status: 'Active',
      classId: '203',
    ),
    Subject(
      id: 's2',
      name: 'English',
      code: 'ENG',
      orderCode: '2',
      status: 'Active',
      classId: '203',
    ),

    // Class 12
    Subject(
      id: 's3',
      name: 'Physics',
      code: 'PHY',
      orderCode: '1',
      status: 'Active',
      classId: '302',
    ),
    Subject(
      id: 's4',
      name: 'Chemistry',
      code: 'CHE',
      orderCode: '2',
      status: 'Active',
      classId: '302',
    ),

    // Bachelors 1st Semester
    Subject(
      id: 's5',
      name: 'C Programming',
      code: 'CPR',
      orderCode: '1',
      status: 'Active',
      classId: '401',
    ),
    Subject(
      id: 's6',
      name: 'English I',
      code: 'ENG1_B',
      orderCode: '2',
      status: 'Active',
      classId: '401',
    ),
  ];

  final List<Exercise> _mockExercises = [];

  final List<QuestionBank> _mockBanks = [
    QuestionBank(
      id: 'qb1',
      title: 'Mathematics (Obj)',
      year: '2025',
      programType: 'Secondary',
      classGrade: 'Class 10',
      subject: 'Mathematics',
      institution: 'Online Academy',
      board: 'State',
      status: 'Active',
      subjectId: 's1',
      classId: '203',
      programTypeId: '2',
      createdBy: 'admin',
    ),
    QuestionBank(
      id: 'qb2',
      title: 'English (Sub)',
      year: '2025',
      programType: 'Secondary',
      classGrade: 'Class 10',
      subject: 'English',
      institution: 'Online Academy',
      board: 'State',
      status: 'Published',
      subjectId: 's2',
      classId: '203',
      programTypeId: '2',
      createdBy: 'admin',
    ),
    QuestionBank(
      id: 'qb3',
      title: 'Physics (Obj)',
      year: '2025',
      programType: '+2',
      classGrade: 'Class 12',
      subject: 'Physics',
      institution: 'Online Academy',
      board: 'National',
      status: 'Active',
      subjectId: 's3',
      classId: '302',
      programTypeId: '3',
      createdBy: 'admin',
    ),
    QuestionBank(
      id: 'qb4',
      title: 'C Programming Basics',
      year: '2025',
      programType: 'Bachelors',
      classGrade: '1st Semester',
      subject: 'C Programming',
      institution: 'Online Academy',
      board: 'University',
      status: 'Active',
      subjectId: 's5',
      classId: '401',
      programTypeId: '4',
      createdBy: 'admin',
    ),
  ];

  final Map<String, List<Question>> _mockQuestions = {
    'qb1': [
      Question(
        id: 'q1',
        type: 'MCQ',
        text: 'What is the sum of angles in a triangle?',
        options: [
          MCQOption(id: 'o1', text: '90 degrees', isCorrect: false, orderCode: '0', status: 'active'),
          MCQOption(id: 'o2', text: '180 degrees', isCorrect: true, orderCode: '1', status: 'active'),
          MCQOption(id: 'o3', text: '360 degrees', isCorrect: false, orderCode: '2', status: 'active'),
        ],
        marks: 2.0,
        difficulty: 'Easy',
        status: 'active',
        questionBankId: 'qb1',
      ),
      Question(
        id: 'q2',
        type: 'TF',
        text: 'A square is a rectangle with four equal sides.',
        options: [
          MCQOption(id: 'tf1', text: 'True', isCorrect: true, orderCode: '0', status: 'active'),
          MCQOption(id: 'tf2', text: 'False', isCorrect: false, orderCode: '1', status: 'active'),
        ],
        marks: 1.0,
        difficulty: 'Easy',
        status: 'active',
        questionBankId: 'qb1',
      ),
      Question(
        id: 'q3',
        type: 'MCQ',
        text: 'Which number is prime?',
        options: [
          MCQOption(id: 'o4', text: '4', isCorrect: false, orderCode: '0', status: 'active'),
          MCQOption(id: 'o5', text: '7', isCorrect: true, orderCode: '1', status: 'active'),
          MCQOption(id: 'o6', text: '9', isCorrect: false, orderCode: '2', status: 'active'),
        ],
        marks: 2.0,
        difficulty: 'Medium',
        status: 'active',
        questionBankId: 'qb1',
      ),
    ],
    'qb2': [
      Question(
        id: 'q4',
        type: 'FIB',
        text: 'The primary language spoken in the UK is ______.',
        options: [],
        correctAnswer: 'English',
        marks: 2.0,
        difficulty: 'Easy',
        status: 'active',
        questionBankId: 'qb2',
      ),
      Question(
        id: 'q5',
        type: 'Subjective',
        text: 'Briefly describe the importance of grammar in writing.',
        options: [],
        marks: 10.0,
        difficulty: 'Medium',
        status: 'active',
        questionBankId: 'qb2',
      ),
    ],
    'qb3': [],
    'qb4': [],
  };

  final List<Exam> _mockExams = [
    Exam(
      id: "exam1",
      name: "Class 10 Math Final",
      subjectId: "s1",
      classId: "203",
      programTypeId: "2",
      questionBankId: "qb1",
      durationMinutes: 45,
      totalMarks: 5,
      status: "Published",
      createdBy: "Teacher Kabita",
    ),
    Exam(
      id: "exam2",
      name: "English Proficiency Exam",
      subjectId: "s2",
      classId: "203",
      programTypeId: "2",
      questionBankId: "qb2",
      durationMinutes: 60,
      totalMarks: 12,
      status: "Published",
      createdBy: "Teacher Sarah",
    ),
  ];

  // Fetch Methods
  Future<List<ProgramType>> getProgramTypes() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _mockProgramTypes;
  }

  Future<List<ClassModel>> getClasses() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _mockClasses;
  }

  Future<List<Subject>> getSubjects() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _mockSubjects;
  }

  Future<List<QuestionBank>> getQuestionBanks() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _mockBanks;
  }

  Future<List<Question>> getQuestionsByBank(String bankId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _mockQuestions[bankId] ?? [];
  }

  // CRUD Methods for QuestionBank
  Future<void> addQuestionBank(QuestionBank item) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _mockBanks.add(item);
  }

  Future<void> updateQuestionBank(QuestionBank item) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _mockBanks.indexWhere((b) => b.id == item.id);
    if (index != -1) _mockBanks[index] = item;
  }

  Future<void> deleteQuestionBank(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _mockBanks.removeWhere((b) => b.id == id);
  }

  // CRUD for Question
  Future<void> addQuestion(Question question) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final bankId = question.questionBankId;
    if (bankId == null) return;

    if (!_mockQuestions.containsKey(bankId)) {
      _mockQuestions[bankId] = [];
    }
    _mockQuestions[bankId]!.add(question);

    final bankIndex = _mockBanks.indexWhere((b) => b.id == bankId);
    if (bankIndex != -1) {
      _mockBanks[bankIndex].questions.add(question);
    }
  }

  Future<void> updateQuestion(Question question) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final bankId = question.questionBankId;
    if (bankId == null) return;

    if (_mockQuestions.containsKey(bankId)) {
      final questions = _mockQuestions[bankId]!;
      final index = questions.indexWhere((q) => q.id == question.id);
      if (index != -1) {
        questions[index] = question;
        final bankIndex = _mockBanks.indexWhere((b) => b.id == bankId);
        if (bankIndex != -1) {
          final qIndex = _mockBanks[bankIndex].questions.indexWhere((q) => q.id == question.id);
          if (qIndex != -1) {
            _mockBanks[bankIndex].questions[qIndex] = question;
          }
        }
      }
    }
  }

  Future<void> deleteQuestion(String questionId, String bankId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (_mockQuestions.containsKey(bankId)) {
      _mockQuestions[bankId]!.removeWhere((q) => q.id == questionId);
      final bankIndex = _mockBanks.indexWhere((b) => b.id == bankId);
      if (bankIndex != -1) {
        _mockBanks[bankIndex].questions.removeWhere((q) => q.id == questionId);
      }
    }
  }

  // CRUD for Exercises
  Future<List<Exercise>> getExercises() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _mockExercises;
  }

  Future<void> addExercise(Exercise ex) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _mockExercises.add(ex);
  }

  Future<void> updateExercise(Exercise ex) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _mockExercises.indexWhere((e) => e.id == ex.id);
    if (index != -1) _mockExercises[index] = ex;
  }

  Future<void> deleteExercise(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _mockExercises.removeWhere((e) => e.id == id);
  }

  // CRUD for ProgramType
  Future<void> addProgramType(ProgramType pt) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _mockProgramTypes.add(pt);
  }

  Future<void> updateProgramType(ProgramType pt) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final idx = _mockProgramTypes.indexWhere((p) => p.id == pt.id);
    if (idx != -1) _mockProgramTypes[idx] = pt;
  }

  Future<void> deleteProgramType(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _mockProgramTypes.removeWhere((p) => p.id == id);
  }

  // CRUD for ClassModel
  Future<void> addClass(ClassModel c) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _mockClasses.add(c);
  }

  Future<void> updateClass(ClassModel c) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final idx = _mockClasses.indexWhere((e) => e.id == c.id);
    if (idx != -1) _mockClasses[idx] = c;
  }

  Future<void> deleteClass(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _mockClasses.removeWhere((c) => c.id == id);
  }

  // CRUD for Subject
  Future<void> addSubject(Subject s) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _mockSubjects.add(s);
  }

  Future<void> updateSubject(Subject s) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final idx = _mockSubjects.indexWhere((e) => e.id == s.id);
    if (idx != -1) _mockSubjects[idx] = s;
  }

  Future<void> deleteSubject(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _mockSubjects.removeWhere((s) => s.id == id);
  }

  Future<void> toggleQuestionBankStatus(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _mockBanks.indexWhere((b) => b.id == id);
    if (index != -1) {
      final currentStatus = _mockBanks[index].status;
      final newStatus =
      (currentStatus == 'Active' || currentStatus == 'Published')
          ? 'Inactive'
          : 'Active';

      _mockBanks[index] = QuestionBank(
        id: _mockBanks[index].id,
        title: _mockBanks[index].title,
        year: _mockBanks[index].year,
        programType: _mockBanks[index].programType,
        classGrade: _mockBanks[index].classGrade,
        subject: _mockBanks[index].subject,
        institution: _mockBanks[index].institution,
        board: _mockBanks[index].board,
        description: _mockBanks[index].description,
        status: newStatus,
        subjectId: _mockBanks[index].subjectId,
        classId: _mockBanks[index].classId,
        programTypeId: _mockBanks[index].programTypeId,
        createdBy: _mockBanks[index].createdBy,
        questions: _mockBanks[index].questions,
      );
    }
  }

  // Exams
  Future<List<Exam>> getExams({String? status}) async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (status != null) {
      return _mockExams.where((e) => e.status == status).toList();
    }
    return _mockExams;
  }

  Future<void> saveExam(Exam exam) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _mockExams.add(exam);
  }
}
