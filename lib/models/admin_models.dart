class ProgramType {
  final String id;
  final String name;
  final String code;
  final String status;

  ProgramType({required this.id, required this.name, required this.code, required this.status});
}

class ClassModel {
  final String id;
  final String name;
  final String longName;
  final String shortName;
  final String orderCode;
  final String status;
  final String programTypeId;

  ClassModel({
    required this.id,
    required this.name,
    required this.longName,
    required this.shortName,
    required this.orderCode,
    required this.status,
    required this.programTypeId,
  });
}

class Subject {
  final String id;
  final String name;
  final String code;
  final String orderCode;
  final String status;
  final String classId;

  Subject({
    required this.id,
    required this.name,
    required this.code,
    required this.orderCode,
    required this.status,
    required this.classId,
  });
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

  Exercise({
    required this.id,
    required this.name,
    required this.orderCode,
    required this.description,
    required this.status,
    required this.subjectId,
    required this.createdBy,
    this.updatedBy,
  });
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

  QuestionBank({
    required this.id,
    required this.title,
    required this.year,
    required this.institution,
    required this.board,
    required this.description,
    required this.status,
    required this.programTypeId,
    required this.classId,
    required this.subjectId,
    required this.createdBy,
    this.updatedBy,
  });
}

class Question {
  final String id;
  final String type; // e.g., MCQ, Theory
  final String text;
  final String? image;
  final double marks;
  final String difficulty; // e.g., Easy, Medium, Hard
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

  Question({
    required this.id,
    required this.type,
    required this.text,
    this.image,
    required this.marks,
    required this.difficulty,
    this.explanation,
    this.hint,
    required this.status,
    this.subjectId,
    this.classId,
    this.exerciseId,
    this.questionBankId,
    required this.createdBy,
    this.updatedBy,
    required this.options,
  });

  int get correctAnswerIndex => options.indexWhere((o) => o.isCorrect);
}

class MCQOption {
  final String id;
  final String text;
  final String? image;
  final bool isCorrect;
  final String orderCode;
  final String status;

  MCQOption({
    required this.id,
    required this.text,
    this.image,
    required this.isCorrect,
    required this.orderCode,
    required this.status,
  });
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

  Exam({
    required this.id,
    required this.name,
    required this.subjectId,
    required this.classId,
    required this.programTypeId,
    required this.questionBankId,
    required this.durationMinutes,
    required this.totalMarks,
    required this.status,
    required this.createdBy,
  });
}

class StudentAttempt {
  final String id;
  final String examId;
  final String studentEmail;
  final Map<String, int> answers; // questionId -> selectedOptionIndex
  final DateTime startTime;
  final DateTime? submitTime;
  final double score;

  StudentAttempt({
    required this.id,
    required this.examId,
    required this.studentEmail,
    required this.answers,
    required this.startTime,
    this.submitTime,
    required this.score,
  });
}
