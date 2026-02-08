import '../viewmodels/exam_model.dart';

final List<ExamModel> dummyExams = [
  ExamModel(
    id: '1',
    title: 'Mathematics Mid-Term',
    subject: 'Mathematics',
    durationMinutes: 45,
    displayQuestionCount: 3,
    questions: [
      QuestionModel(
        id: 'q1',
        type: 'MCQ',
        text: 'What is the value of Pi (to 2 decimal places)?',
        options: ['3.12', '3.14', '3.16', '3.18'],
        correctOptionIndex: 1,
        marks: 1.0,
      ),
      QuestionModel(
        id: 'q2',
        type: 'MCQ',
        text: 'What is the square root of 144?',
        options: ['10', '11', '12', '13'],
        correctOptionIndex: 2,
        marks: 1.0,
      ),
      QuestionModel(
        id: 'q3',
        type: 'MCQ',
        text: 'Solve: 5 * (4 + 3)',
        options: ['35', '23', '31', '20'],
        correctOptionIndex: 0,
        marks: 1.0,
      ),
    ],
  ),
  ExamModel(
    id: '2',
    title: 'Physics Quiz',
    subject: 'Physics',
    durationMinutes: 30,
    displayQuestionCount: 2,
    questions: [
      QuestionModel(
        id: 'p1',
        type: 'MCQ',
        text: 'What is the unit of Force?',
        options: ['Joule', 'Newton', 'Watt', 'Pascal'],
        correctOptionIndex: 1,
        marks: 1.0,
      ),
      QuestionModel(
        id: 'p2',
        type: 'MCQ',
        text: 'What is the speed of light approximately?',
        options: ['3 x 10^5 m/s', '3 x 10^6 m/s', '3 x 10^7 m/s', '3 x 10^8 m/s'],
        correctOptionIndex: 3,
        marks: 1.0,
      ),
    ],
  ),
];
