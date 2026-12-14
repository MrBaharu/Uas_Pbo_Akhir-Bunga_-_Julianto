import 'package:flutter_test/flutter_test.dart';
import 'package:elektro/modules/sqlite_quiz/models/quiz_question.dart';

void main() {
  test('polymorphic question validation works', () {
    final List<QuizQuestion> questions = <QuizQuestion>[
      MultipleChoiceQuestion.quick(
        text: 'Apa hasil 2 + 2?',
        options: const <String>['3', '4', '5', '6'],
        correctIndex: 1,
      ),
      TrueFalseQuestion(
        text: 'Dart adalah bahasa pemrograman.',
        correctAnswer: true,
        category: 'Pemrograman',
        difficulty: 'Mudah',
      ),
    ];

    expect(questions[0].isCorrect(1), isTrue);
    expect(questions[1].isCorrect(0), isTrue);
  });
}
