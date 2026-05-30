import 'quiz_models.dart';

class QuizRepository {
  Future<List<Quiz>> listQuizzes() async {
    return const [
      Quiz(
        id: 'qz1',
        title: 'India MCQ Set (Demo)',
        questions: [
          QuizQuestion(
            id: 'q1',
            prompt: 'भारताची राजधानी कोणती?',
            options: [
              QuizOption(id: 'a', text: 'मुंबई'),
              QuizOption(id: 'b', text: 'दिल्ली (नवी दिल्ली)'),
              QuizOption(id: 'c', text: 'कोलकाता'),
              QuizOption(id: 'd', text: 'चेन्नई'),
            ],
            correctOptionId: 'b',
          ),
          QuizQuestion(
            id: 'q2',
            prompt: 'भारतीय राष्ट्रीय पक्षी कोणता?',
            options: [
              QuizOption(id: 'a', text: 'मोर'),
              QuizOption(id: 'b', text: 'कावळा'),
              QuizOption(id: 'c', text: 'गरुड'),
              QuizOption(id: 'd', text: 'चिमणी'),
            ],
            correctOptionId: 'a',
          ),
          QuizQuestion(
            id: 'q3',
            prompt: 'भारताचा राष्ट्रीय खेळ (सामान्य GK मध्ये विचारला जाणारा) कोणता?',
            options: [
              QuizOption(id: 'a', text: 'क्रिकेट'),
              QuizOption(id: 'b', text: 'हॉकी'),
              QuizOption(id: 'c', text: 'कबड्डी'),
              QuizOption(id: 'd', text: 'फुटबॉल'),
            ],
            correctOptionId: 'b',
          ),
          QuizQuestion(
            id: 'q4',
            prompt: 'भारताचा राष्ट्रीय ध्वज किती रंगांचा आहे?',
            options: [
              QuizOption(id: 'a', text: '2'),
              QuizOption(id: 'b', text: '3'),
              QuizOption(id: 'c', text: '4'),
              QuizOption(id: 'd', text: '5'),
            ],
            correctOptionId: 'b',
          ),
        ],
      ),
      Quiz(
        id: 'qz2',
        title: 'English Practice (Timed demo)',
        questions: [
          QuizQuestion(
            id: 'e1',
            prompt: 'What is the capital of India?',
            options: [
              QuizOption(id: 'a', text: 'Mumbai'),
              QuizOption(id: 'b', text: 'New Delhi'),
              QuizOption(id: 'c', text: 'Kolkata'),
              QuizOption(id: 'd', text: 'Chennai'),
            ],
            correctOptionId: 'b',
          ),
          QuizQuestion(
            id: 'e2',
            prompt: 'Which planet is known as the Red Planet?',
            options: [
              QuizOption(id: 'a', text: 'Venus'),
              QuizOption(id: 'b', text: 'Mars'),
              QuizOption(id: 'c', text: 'Jupiter'),
              QuizOption(id: 'd', text: 'Saturn'),
            ],
            correctOptionId: 'b',
          ),
          QuizQuestion(
            id: 'e3',
            prompt: 'What is 15 × 4?',
            options: [
              QuizOption(id: 'a', text: '45'),
              QuizOption(id: 'b', text: '60'),
              QuizOption(id: 'c', text: '54'),
              QuizOption(id: 'd', text: '40'),
            ],
            correctOptionId: 'b',
          ),
          QuizQuestion(
            id: 'e4',
            prompt: 'Which gas do plants absorb from the atmosphere?',
            options: [
              QuizOption(id: 'a', text: 'Oxygen'),
              QuizOption(id: 'b', text: 'Nitrogen'),
              QuizOption(id: 'c', text: 'Carbon dioxide'),
              QuizOption(id: 'd', text: 'Hydrogen'),
            ],
            correctOptionId: 'c',
          ),
          QuizQuestion(
            id: 'e5',
            prompt: 'Who wrote “Romeo and Juliet”?',
            options: [
              QuizOption(id: 'a', text: 'Charles Dickens'),
              QuizOption(id: 'b', text: 'William Shakespeare'),
              QuizOption(id: 'c', text: 'Jane Austen'),
              QuizOption(id: 'd', text: 'Mark Twain'),
            ],
            correctOptionId: 'b',
          ),
        ],
      ),
    ];
  }

  Future<Quiz?> getById(String id) async {
    final all = await listQuizzes();
    for (final q in all) {
      if (q.id == id) return q;
    }
    return null;
  }
}

