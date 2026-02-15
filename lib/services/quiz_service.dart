// lib/services/quiz_service.dart

import 'package:english_word_app/models/word_model.dart';
import 'dart:math';

class QuizService {
  static final QuizService _instance = QuizService._internal();
  
  factory QuizService() {
    return _instance;
  }
  
  QuizService._internal();
  
  final Random _random = Random();
  
  List<QuizQuestion> generateQuizQuestions(
    List<WordModel> words, {
    int questionsPerWord = 2,
  }) {
    final questions = <QuizQuestion>[];
    
    for (final word in words) {
      // Generate different question types for variety
      final questionTypes = ['meaning', 'fill_blank', 'synonym'];
      
      for (int i = 0; i < questionsPerWord && i < 2; i++) {
        final questionType = questionTypes[i % questionTypes.length];
        
        switch (questionType) {
          case 'meaning':
            questions.add(_generateMeaningQuestion(word, words));
            break;
          case 'fill_blank':
            if (word.exampleSentences.isNotEmpty) {
              questions.add(_generateFillBlankQuestion(word, words));
            }
            break;
          case 'synonym':
            if (word.synonyms.isNotEmpty) {
              questions.add(_generateSynonymQuestion(word));
            }
            break;
        }
      }
    }
    
    return questions;
  }
  
  QuizQuestion _generateMeaningQuestion(WordModel word, List<WordModel> allWords) {
    final correctMeaning = word.meanings[_random.nextInt(word.meanings.length)];
    final options = <String>[correctMeaning];
    
    // Add wrong options from other words
    final otherWords = allWords.where((w) => w.word != word.word).toList();
    otherWords.shuffle(_random);
    
    for (final otherWord in otherWords) {
      if (options.length < 4) {
        final wrongMeaning = otherWord.meanings[_random.nextInt(otherWord.meanings.length)];
        if (!options.contains(wrongMeaning)) {
          options.add(wrongMeaning);
        }
      }
    }
    
    // If we don't have enough options, add generic ones
    while (options.length < 4) {
      final generic = [
        'Başka bir şey',
        'Olumsuz anlam',
        'Teknik bir terim',
        'Antonym'
      ];
      final gen = generic[_random.nextInt(generic.length)];
      if (!options.contains(gen)) {
        options.add(gen);
      }
    }
    
    options.shuffle(_random);
    
    return QuizQuestion(
      id: '${word.id}_meaning_${DateTime.now().millisecondsSinceEpoch}',
      questionType: 'meaning',
      correctWord: word.word,
      options: options,
      question: '\'${word.word}\' kelimesinin anlamı nedir?',
      answer: correctMeaning,
    );
  }
  
  QuizQuestion _generateFillBlankQuestion(WordModel word, List<WordModel> allWords) {
    final sentence = word.exampleSentences[_random.nextInt(word.exampleSentences.length)];
    final blankedSentence = sentence.english.replaceFirst(word.word, '______');
    
    final options = <String>[word.word];
    
    // Add wrong options
    final otherWords = allWords.where((w) => w.word != word.word).toList();
    otherWords.shuffle(_random);
    
    for (final otherWord in otherWords) {
      if (options.length < 4) {
        options.add(otherWord.word);
      }
    }
    
    options.shuffle(_random);
    
    return QuizQuestion(
      id: '${word.id}_fill_${DateTime.now().millisecondsSinceEpoch}',
      questionType: 'fill_blank',
      correctWord: word.word,
      options: options,
      question: 'Cümlede boşluğa hangi kelime gelir?',
      sentence: blankedSentence,
      answer: word.word,
    );
  }
  
  QuizQuestion _generateSynonymQuestion(WordModel word) {
    final correctSynonym = word.synonyms[_random.nextInt(word.synonyms.length)];
    final options = <String>[correctSynonym];
    
    // Add wrong synonyms
    final synonymOptions = [
      'difficult', 'easy', 'happy', 'sad', 'beautiful', 'ugly', 'fast', 'slow',
      'big', 'small', 'good', 'bad', 'new', 'old', 'rich', 'poor'
    ];
    
    synonymOptions.shuffle(_random);
    for (final option in synonymOptions) {
      if (options.length < 4 && option != correctSynonym) {
        options.add(option);
      }
    }
    
    options.shuffle(_random);
    
    return QuizQuestion(
      id: '${word.id}_synonym_${DateTime.now().millisecondsSinceEpoch}',
      questionType: 'synonym',
      correctWord: word.word,
      options: options,
      question: '\'${word.word}\' kelimesinin eş anlamı nedir?',
      answer: correctSynonym,
    );
  }
  
  // Soruyu cevapla ve sonucu değerlendir
  bool evaluateAnswer(QuizQuestion question, String userAnswer) {
    return userAnswer.toLowerCase() == question.answer.toLowerCase();
  }
  
  // Quiz sonucunu oluştur
  QuizResult createQuizResult(
    List<QuizQuestion> questions,
    List<String> userAnswers,
    List<String> wordsInQuiz,
  ) {
    int correctCount = 0;
    for (int i = 0; i < questions.length; i++) {
      if (evaluateAnswer(questions[i], userAnswers[i])) {
        correctCount++;
      }
    }
    
    return QuizResult(
      date: DateTime.now(),
      totalQuestions: questions.length,
      correctAnswers: correctCount,
      wordsInQuiz: wordsInQuiz,
    );
  }
}