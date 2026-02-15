// lib/models/word_model.dart

class WordModel {
  String id;
  String word;
  List<String> meanings;
  List<ExampleSentence> exampleSentences;
  String pronunciation;
  String wordType;
  List<String> synonyms;
  late DateTime addedDate;
  int reviewCount;
  int correctAnswers;
  late List<String> testDates;
  
  WordModel({
    required this.id,
    required this.word,
    required this.meanings,
    required this.exampleSentences,
    required this.pronunciation,
    required this.wordType,
    required this.synonyms,
    DateTime? addedDate,
    this.reviewCount = 0,
    this.correctAnswers = 0,
    List<String>? testDates,
  }) {
    this.addedDate = addedDate ?? DateTime.now();
    this.testDates = testDates ?? [];
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'word': word,
      'meanings': meanings,
      'exampleSentences': exampleSentences.map((e) => e.toMap()).toList(),
      'pronunciation': pronunciation,
      'wordType': wordType,
      'synonyms': synonyms,
      'addedDate': addedDate.toIso8601String(),
      'reviewCount': reviewCount,
      'correctAnswers': correctAnswers,
      'testDates': testDates,
    };
  }

  factory WordModel.fromMap(Map<String, dynamic> map) {
    return WordModel(
      id: map['id'] ?? '',
      word: map['word'] ?? '',
      meanings: List<String>.from(map['meanings'] ?? []),
      exampleSentences: (map['exampleSentences'] as List?)
          ?.map((e) => ExampleSentence.fromMap(e))
          .toList() ?? [],
      pronunciation: map['pronunciation'] ?? '',
      wordType: map['wordType'] ?? '',
      synonyms: List<String>.from(map['synonyms'] ?? []),
      addedDate: map['addedDate'] != null
          ? DateTime.parse(map['addedDate'])
          : DateTime.now(),
      reviewCount: map['reviewCount'] ?? 0,
      correctAnswers: map['correctAnswers'] ?? 0,
      testDates: List<String>.from(map['testDates'] ?? []),
    );
  }
}

class ExampleSentence {
  String english;
  String turkish;
  
  ExampleSentence({
    required this.english,
    required this.turkish,
  });

  Map<String, dynamic> toMap() {
    return {
      'english': english,
      'turkish': turkish,
    };
  }

  factory ExampleSentence.fromMap(Map<String, dynamic> map) {
    return ExampleSentence(
      english: map['english'] ?? '',
      turkish: map['turkish'] ?? '',
    );
  }
}

class DailyLearningRecord {
  DateTime date;
  int wordsLearned;
  late List<String> wordIds;
  
  DailyLearningRecord({
    required this.date,
    required this.wordsLearned,
    List<String>? wordIds,
  }) {
    this.wordIds = wordIds ?? [];
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'wordsLearned': wordsLearned,
      'wordIds': wordIds,
    };
  }

  factory DailyLearningRecord.fromMap(Map<String, dynamic> map) {
    return DailyLearningRecord(
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      wordsLearned: map['wordsLearned'] ?? 0,
      wordIds: List<String>.from(map['wordIds'] ?? []),
    );
  }
}

class QuizQuestion {
  String id;
  String questionType;
  String correctWord;
  List<String> options;
  String question;
  String? sentence;
  String answer;
  
  QuizQuestion({
    required this.id,
    required this.questionType,
    required this.correctWord,
    required this.options,
    required this.question,
    required this.answer,
    this.sentence,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'questionType': questionType,
      'correctWord': correctWord,
      'options': options,
      'question': question,
      'sentence': sentence,
      'answer': answer,
    };
  }

  factory QuizQuestion.fromMap(Map<String, dynamic> map) {
    return QuizQuestion(
      id: map['id'] ?? '',
      questionType: map['questionType'] ?? '',
      correctWord: map['correctWord'] ?? '',
      options: List<String>.from(map['options'] ?? []),
      question: map['question'] ?? '',
      answer: map['answer'] ?? '',
      sentence: map['sentence'],
    );
  }
}

class QuizResult {
  DateTime date;
  int totalQuestions;
  int correctAnswers;
  List<String> wordsInQuiz;
  late double successRate;
  
  QuizResult({
    required this.date,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wordsInQuiz,
  }) {
    successRate = (correctAnswers / totalQuestions) * 100;
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'totalQuestions': totalQuestions,
      'correctAnswers': correctAnswers,
      'wordsInQuiz': wordsInQuiz,
      'successRate': successRate,
    };
  }

  factory QuizResult.fromMap(Map<String, dynamic> map) {
    return QuizResult(
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      totalQuestions: map['totalQuestions'] ?? 0,
      correctAnswers: map['correctAnswers'] ?? 0,
      wordsInQuiz: List<String>.from(map['wordsInQuiz'] ?? []),
    );
  }
}