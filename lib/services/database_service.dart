// lib/services/database_service.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:english_word_app/models/word_model.dart';
import 'package:uuid/uuid.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  
  factory DatabaseService() {
    return _instance;
  }
  
  DatabaseService._internal();
  
  late SharedPreferences _prefs;
  
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _initializeDefaultSettings();
  }
  
  void _initializeDefaultSettings() {
    if (!_prefs.containsKey('daily_word_count')) {
      _prefs.setInt('daily_word_count', 10);
    }
  }
  
  // Settings Management
  Future<void> setDailyWordCount(int count) async {
    await _prefs.setInt('daily_word_count', count);
  }
  
  int getDailyWordCount() {
    return _prefs.getInt('daily_word_count') ?? 10;
  }

  Future<void> setQuizSize(int size) async {
    await _prefs.setInt('quiz_size', size);
  }
  
  int getQuizSize() {
    return _prefs.getInt('quiz_size') ?? 10;
  }
  
  // Word Management
  Future<void> addWord(WordModel word) async {
    word.id = const Uuid().v4();
    
    List<String> words = _prefs.getStringList('words') ?? [];
    final wordJson = jsonEncode(word.toMap());
    words.add(wordJson);
    
    await _prefs.setStringList('words', words);
  }
  
  Future<void> deleteWord(String wordId) async {
    List<String> words = _prefs.getStringList('words') ?? [];
    words.removeWhere((w) {
      final map = jsonDecode(w) as Map<String, dynamic>;
      return map['id'] == wordId;
    });
    await _prefs.setStringList('words', words);
  }
  
  WordModel? getWord(String wordId) {
    List<String> words = _prefs.getStringList('words') ?? [];
    try {
      for (String w in words) {
        final map = jsonDecode(w) as Map<String, dynamic>;
        if (map['id'] == wordId) {
          return WordModel.fromMap(map);
        }
      }
    } catch (e) {
      print('Error getting word: $e');
    }
    return null;
  }
  
  List<WordModel> getAllWords() {
    List<String> words = _prefs.getStringList('words') ?? [];
    List<WordModel> result = [];
    
    try {
      for (String w in words) {
        final map = jsonDecode(w) as Map<String, dynamic>;
        result.add(WordModel.fromMap(map));
      }
    } catch (e) {
      print('Error getting all words: $e');
    }
    
    return result;
  }
  
  bool wordExists(String word) {
    return getAllWords().any((w) => w.word.toLowerCase() == word.toLowerCase());
  }
  
  // Daily Learning Records
  Future<void> recordDailyLearning(List<String> wordIds) async {
    final today = DateTime.now();
    final dateKey = '${today.year}-${today.month}-${today.day}';
    
    final record = DailyLearningRecord(
      date: DateTime(today.year, today.month, today.day),
      wordsLearned: wordIds.length,
      wordIds: wordIds,
    );
    
    Map<String, String> records = _getDailyRecordsMap();
    records[dateKey] = jsonEncode(record.toMap());
    
    await _prefs.setStringList('daily_records', 
      records.entries.map((e) => '${e.key}|${e.value}').toList()
    );
  }
  
  Map<String, String> _getDailyRecordsMap() {
    List<String> recordsList = _prefs.getStringList('daily_records') ?? [];
    Map<String, String> result = {};
    
    for (String record in recordsList) {
      final parts = record.split('|');
      if (parts.length == 2) {
        result[parts[0]] = parts[1];
      }
    }
    
    return result;
  }
  
  List<DailyLearningRecord> getAllDailyRecords() {
    Map<String, String> recordsMap = _getDailyRecordsMap();
    List<DailyLearningRecord> result = [];
    
    try {
      for (String value in recordsMap.values) {
        final map = jsonDecode(value) as Map<String, dynamic>;
        result.add(DailyLearningRecord.fromMap(map));
      }
    } catch (e) {
      print('Error getting daily records: $e');
    }
    
    return result;
  }
  
  DailyLearningRecord? getDailyRecord(DateTime date) {
    final dateKey = '${date.year}-${date.month}-${date.day}';
    Map<String, String> recordsMap = _getDailyRecordsMap();
    
    if (recordsMap.containsKey(dateKey)) {
      try {
        final map = jsonDecode(recordsMap[dateKey]!) as Map<String, dynamic>;
        return DailyLearningRecord.fromMap(map);
      } catch (e) {
        print('Error getting daily record: $e');
      }
    }
    
    return null;
  }
  
  // Quiz Results
  Future<void> saveQuizResult(QuizResult result) async {
    List<String> results = _prefs.getStringList('quiz_results') ?? [];
    results.add(jsonEncode(result.toMap()));
    await _prefs.setStringList('quiz_results', results);
    
    // Update word review counts
    List<WordModel> words = getAllWords();
    for (String wordId in result.wordsInQuiz) {
      final wordIndex = words.indexWhere((w) => w.id == wordId);
      if (wordIndex != -1) {
        words[wordIndex].reviewCount += 1;
        words[wordIndex].testDates.add(DateTime.now().toString().split(' ')[0]);
      }
    }
    
    // Save updated words
    List<String> wordsList = [];
    for (WordModel w in words) {
      wordsList.add(jsonEncode(w.toMap()));
    }
    await _prefs.setStringList('words', wordsList);
  }
  
  List<QuizResult> getAllQuizResults() {
    List<String> results = _prefs.getStringList('quiz_results') ?? [];
    List<QuizResult> quizResults = [];
    
    try {
      for (String r in results) {
        final map = jsonDecode(r) as Map<String, dynamic>;
        quizResults.add(QuizResult.fromMap(map));
      }
    } catch (e) {
      print('Error getting quiz results: $e');
    }
    
    return quizResults;
  }
  
  List<QuizResult> getRecentQuizResults(int days) {
    final now = DateTime.now();
    final cutoffDate = now.subtract(Duration(days: days));
    return getAllQuizResults()
        .where((result) => result.date.isAfter(cutoffDate))
        .toList();
  }
  
  // Statistics
  int getTotalWordsLearned() {
    return getAllWords().length;
  }
  
  int getWordsLearnedToday() {
    final today = DateTime.now();
    final record = getDailyRecord(today);
    return record?.wordsLearned ?? 0;
  }
  
  Map<DateTime, int> getWordsLearnedByDate() {
    final Map<DateTime, int> result = {};
    for (var record in getAllDailyRecords()) {
      result[record.date] = record.wordsLearned;
    }
    return result;
  }
  
  // Get words by review count for spaced repetition
  List<WordModel> getWordsForNextQuiz(int quizSize) {
    final words = getAllWords();
    
    // Sort by review count (ascending) - words with fewer reviews come first
    words.sort((a, b) => a.reviewCount.compareTo(b.reviewCount));
    
    // Take the required number of words
    return words.take(quizSize).toList();
  }
  
  void close() {
    // SharedPreferences otomatik olarak kaydedilir
  }
}