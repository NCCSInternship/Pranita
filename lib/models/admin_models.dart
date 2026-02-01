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

class QuestionBank {
  final String id;
  final String title;
  final String year;
  final String institution;
  final String board;
  final String description;
  final String status;
  final String programTypeId;
  final String classId;
  final String subjectId;
  final String createdBy;
  final String? updatedBy;

  QuestionBank({required this.id, required this.title, required this.year, required this.institution, required this.board, required this.description, required this.status, required this.programTypeId, required this.classId, required this.subjectId, required this.createdBy, this.updatedBy});

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'year': year, 'institution': institution, 'board': board, 'description': description, 'status': status, 'programTypeId': programTypeId, 'classId': classId, 'subjectId': subjectId, 'createdBy': createdBy, 'updatedBy': updatedBy};
  factory QuestionBank.fromJson(Map<String, dynamic> json) => QuestionBank(id: json['id'], title: json['title'], year: json['year'], institution: json['institution'], board: json['board'], description: json['description'], status: json['status'], programTypeId: json['programTypeId'], classId: json['classId'], subjectId: json['subjectId'], createdBy: json['createdBy'], updatedBy: json['updatedBy']);
}

class Question {
  final String id;
  final String type;
  final String text;
  final String? image;
  final double marks;
  final String difficulty;
  final String? explanation;
  final String? hint;
  final String status;
  final String? subjectId;
  final String? classId;
  final String? exerciseId;
  final String? questionBankId;
  final String createdBy;
  final String? updatedBy;
  final List<MCQOption> options;

  Question({required this.id, required this.type, required this.text, this.image, required this.marks, required this.difficulty, this.explanation, this.hint, required this.status, this.subjectId, this.classId, this.exerciseId, this.questionBankId, required this.createdBy, this.updatedBy, required this.options});

  int get correctAnswerIndex => options.indexWhere((o) => o.isCorrect);

  Map<String, dynamic> toJson() => {'id': id, 'type': type, 'text': text, 'image': image, 'marks': marks, 'difficulty': difficulty, 'explanation': explanation, 'hint': hint, 'status': status, 'subjectId': subjectId, 'classId': classId, 'exerciseId': exerciseId, 'questionBankId': questionBankId, 'createdBy': createdBy, 'updatedBy': updatedBy, 'options': options.map((e) => e.toJson()).toList()};
  factory Question.fromJson(Map<String, dynamic> json) => Question(id: json['id'], type: json['type'], text: json['text'], image: json['image'], marks: json['marks'], difficulty: json['difficulty'], explanation: json['explanation'], hint: json['hint'], status: json['status'], subjectId: json['subjectId'], classId: json['classId'], exerciseId: json['exerciseId'], questionBankId: json['questionBankId'], createdBy: json['createdBy'], updatedBy: json['updatedBy'], options: (json['options'] as List).map((e) => MCQOption.fromJson(e)).toList());
}

class MCQOption {
  final String id;
  final String text;
  final String? image;
  final bool isCorrect;
  final String orderCode;
  final String status;

  MCQOption({required this.id, required this.text, this.image, required this.isCorrect, required this.orderCode, required this.status});

  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'image': image, 'isCorrect': isCorrect, 'orderCode': orderCode, 'status': status};
  factory MCQOption.fromJson(Map<String, dynamic> json) => MCQOption(id: json['id'], text: json['text'], image: json['image'], isCorrect: json['isCorrect'], orderCode: json['orderCode'], status: json['status']);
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
  final String status;
  final String createdBy;

  Exam({required this.id, required this.name, required this.subjectId, required this.classId, required this.programTypeId, required this.questionBankId, required this.durationMinutes, required this.totalMarks, required this.status, required this.createdBy});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'subjectId': subjectId, 'classId': classId, 'programTypeId': programTypeId, 'questionBankId': questionBankId, 'durationMinutes': durationMinutes, 'totalMarks': totalMarks, 'status': status, 'createdBy': createdBy};
  factory Exam.fromJson(Map<String, dynamic> json) => Exam(id: json['id'], name: json['name'], subjectId: json['subjectId'], classId: json['classId'], programTypeId: json['programTypeId'], questionBankId: json['questionBankId'], durationMinutes: json['durationMinutes'], totalMarks: json['totalMarks'], status: json['status'], createdBy: json['createdBy']);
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
  factory StudentAttempt.fromJson(Map<String, dynamic> json) => StudentAttempt(id: json['id'], examId: json['examId'], studentEmail: json['studentEmail'], answers: Map<String, int>.from(json['answers']), startTime: DateTime.parse(json['startTime']), submitTime: json['submitTime'] != null ? DateTime.parse(json['submitTime']) : null, score: json['score']);
}
