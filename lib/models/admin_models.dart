import 'mcq_option_model.dart';

class ProgramType {
  final String id;
  final String name;
  final String code;
  final String status;

  ProgramType({required this.id, required this.name, required this.code, required this.status});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'code': code, 'status': status};
  factory ProgramType.fromJson(Map<String, dynamic> json) => ProgramType(id: json['id'], name: json['name'], code: json['code'], status: json['status']);
}

class ClassModel {
  final String id;
  final String name;
  final String longName;
  final String shortName;
  final String orderCode;
  final String status;
  final String programTypeId;

  ClassModel({required this.id, required this.name, required this.longName, required this.shortName, required this.orderCode, required this.status, required this.programTypeId});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'longName': longName, 'shortName': shortName, 'orderCode': orderCode, 'status': status, 'programTypeId': programTypeId};
  factory ClassModel.fromJson(Map<String, dynamic> json) => ClassModel(id: json['id'], name: json['name'], longName: json['longName'], shortName: json['shortName'], orderCode: json['orderCode'], status: json['status'], programTypeId: json['programTypeId']);
}

class Subject {
  final String id;
  final String name;
  final String code;
  final String orderCode;
  final String status;
  final String classId;

  Subject({required this.id, required this.name, required this.code, required this.orderCode, required this.status, required this.classId});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'code': code, 'orderCode': orderCode, 'status': status, 'classId': classId};
  factory Subject.fromJson(Map<String, dynamic> json) => Subject(id: json['id'], name: json['name'], code: json['code'], orderCode: json['orderCode'], status: json['status'], classId: json['classId']);
}

class QuestionBank {
  final String id;
  final String title;
  final String year;
  final String programType;
  final String classGrade;
  final String subject;
  final String institution;
  final String board;
  final String? description;
  final String status;
  final String subjectId;
  final String classId;
  final String programTypeId;
  final String createdBy;
  List<Question> questions;

  QuestionBank({
    required this.id,
    required this.title,
    required this.year,
    required this.programType,
    required this.classGrade,
    required this.subject,
    required this.institution,
    required this.board,
    this.description,
    required this.status,
    required this.subjectId,
    required this.classId,
    required this.programTypeId,
    required this.createdBy,
    this.questions = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'year': year,
    'programType': programType,
    'classGrade': classGrade,
    'subject': subject,
    'institution': institution,
    'board': board,
    'description': description,
    'status': status,
    'subjectId': subjectId,
    'classId': classId,
    'programTypeId': programTypeId,
    'createdBy': createdBy,
    'questions': questions.map((q) => q.toJson()).toList(),
  };

  factory QuestionBank.fromJson(Map<String, dynamic> json) => QuestionBank(
    id: json['id'],
    title: json['title'],
    year: json['year'],
    programType: json['programType'],
    classGrade: json['classGrade'],
    subject: json['subject'],
    institution: json['institution'],
    board: json['board'],
    description: json['description'],
    status: json['status'],
    subjectId: json['subjectId'] ?? "",
    classId: json['classId'] ?? "",
    programTypeId: json['programTypeId'] ?? "",
    createdBy: json['createdBy'] ?? "admin",
    questions: (json['questions'] as List?)?.map((q) => Question.fromJson(q)).toList() ?? [],
  );
}

class Question {
  final String id;
  final String type; // mcq | subjective | fib | tf
  final String text;
  final String? imageUrl;
  final String? explanation;
  final String? hint;
  final List<MCQOption> options;
  final String? correctAnswer; // Added for Fill in the Blanks
  final double marks;
  final String difficulty;
  final String status;
  final String? questionBankId;
  final String? subjectId;
  final String? classId;
  final String? createdBy;
  final String? updatedBy;

  Question({
    required this.id,
    required this.type,
    required this.text,
    this.imageUrl,
    this.explanation,
    this.hint,
    required this.options,
    this.correctAnswer,
    required this.marks,
    required this.difficulty,
    required this.status,
    this.questionBankId,
    this.subjectId,
    this.classId,
    this.createdBy,
    this.updatedBy,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'text': text,
    'imageUrl': imageUrl,
    'explanation': explanation,
    'hint': hint,
    'options': options.map((e) => e.toJson()).toList(),
    'correctAnswer': correctAnswer,
    'marks': marks,
    'difficulty': difficulty,
    'status': status,
    'questionBankId': questionBankId,
    'subjectId': subjectId,
    'classId': classId,
    'createdBy': createdBy,
    'updatedBy': updatedBy,
  };

  factory Question.fromJson(Map<String, dynamic> json) => Question(
    id: json['id'],
    type: json['type'],
    text: json['text'],
    imageUrl: json['imageUrl'],
    explanation: json['explanation'],
    hint: json['hint'],
    options: (json['options'] as List?)?.map((e) => MCQOption.fromJson(e)).toList() ?? [],
    correctAnswer: json['correctAnswer'],
    marks: (json['marks'] as num).toDouble(),
    difficulty: json['difficulty'],
    status: json['status'],
    questionBankId: json['questionBankId'],
    subjectId: json['subjectId'],
    classId: json['classId'],
    createdBy: json['createdBy'],
    updatedBy: json['updatedBy'],
  );
  
  int get correctAnswerIndex => options.indexWhere((o) => o.isCorrect);
}

class Exam {
  final String id;
  final String name;
  final String subjectId;
  final String classId;
  final String programTypeId;
  final String questionBankId;
  final int durationMinutes;
  final double totalMarks;
  final String status; // Draft, Published, Closed
  final String createdBy;

  Exam({required this.id, required this.name, required this.subjectId, required this.classId, required this.programTypeId, required this.questionBankId, required this.durationMinutes, required this.totalMarks, required this.status, required this.createdBy});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'subjectId': subjectId, 'classId': classId, 'programTypeId': programTypeId, 'questionBankId': questionBankId, 'durationMinutes': durationMinutes, 'totalMarks': totalMarks, 'status': status, 'createdBy': createdBy};
  factory Exam.fromJson(Map<String, dynamic> json) => Exam(id: json['id'], name: json['name'], subjectId: json['subjectId'], classId: json['classId'], programTypeId: json['programTypeId'], questionBankId: json['questionBankId'], durationMinutes: json['durationMinutes'], totalMarks: (json['totalMarks'] as num).toDouble(), status: json['status'], createdBy: json['createdBy']);
}

class StudentAttempt {
  final String id;
  final String examId;
  final String studentEmail;
  final Map<String, int> answers;
  final DateTime startTime;
  final DateTime? submitTime;
  final double score;

  StudentAttempt({required this.id, required this.examId, required this.studentEmail, required this.answers, required this.startTime, this.submitTime, required this.score});

  Map<String, dynamic> toJson() => {'id': id, 'examId': examId, 'studentEmail': studentEmail, 'answers': answers, 'startTime': startTime.toIso8601String(), 'submitTime': submitTime?.toIso8601String(), 'score': score};
  factory StudentAttempt.fromJson(Map<String, dynamic> json) => StudentAttempt(id: json['id'], examId: json['examId'], studentEmail: json['studentEmail'], answers: Map<String, int>.from(json['answers']), startTime: DateTime.parse(json['startTime']), submitTime: json['submitTime'] != null ? DateTime.parse(json['submitTime']) : null, score: (json['score'] as num).toDouble());
}

class Exercise {
  final String id;
  final String name;
  final String orderCode;
  final String description;
  final String status;
  final String subjectId;
  final String createdBy;
  final String? updatedBy;

  Exercise({required this.id, required this.name, required this.orderCode, required this.description, required this.status, required this.subjectId, required this.createdBy, this.updatedBy});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'orderCode': orderCode, 'description': description, 'status': status, 'subjectId': subjectId, 'createdBy': createdBy, 'updatedBy': updatedBy};
  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(id: json['id'], name: json['name'], orderCode: json['orderCode'], description: json['description'], status: json['status'], subjectId: json['subjectId'], createdBy: json['createdBy'], updatedBy: json['updatedBy']);
}
