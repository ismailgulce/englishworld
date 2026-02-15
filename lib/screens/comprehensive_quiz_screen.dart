// lib/screens/comprehensive_quiz_screen.dart

import 'package:flutter/material.dart';
import 'package:english_word_app/services/database_service.dart';
import 'package:english_word_app/services/claude_quiz_service.dart';
import 'package:english_word_app/models/word_model.dart';

class ComprehensiveQuizScreen extends StatefulWidget {
  const ComprehensiveQuizScreen({Key? key}) : super(key: key);

  @override
  State<ComprehensiveQuizScreen> createState() =>
      _ComprehensiveQuizScreenState();
}

class _ComprehensiveQuizScreenState extends State<ComprehensiveQuizScreen> {
  final DatabaseService _dbService = DatabaseService();
  
  List<QuizQuestion> _questions = [];
  List<String> _userAnswers = [];
  int _currentQuestionIndex = 0;
  bool _isQuizStarted = false;
  bool _isQuizFinished = false;
  bool _isLoadingQuestions = false;
  int _selectedQuizSize = 10;
  QuizResult? _quizResult;

  void _startQuiz() async {
    final words = _dbService.getAllWords();
    
    if (words.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kelime havuzunda kelime yok!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoadingQuestions = true);

    // Quiz size ayarlanmış değeri al
    final quizSize = _dbService.getQuizSize();
    
    // Kelime sayısı quote size'dan az ise tüm kelimeleri kullan
    final actualSize = quizSize > words.length ? words.length : quizSize;
    
    // En az review count'u olanları seç
    final quizWords = _dbService.getWordsForNextQuiz(actualSize);

    // Claude'a sorular soruştur
    final questions = await ClaudeQuizService.generateQuizQuestionsWithClaude(quizWords);

    setState(() {
      _questions = questions;
      _userAnswers = List.filled(questions.length, '');
      _isQuizStarted = true;
      _currentQuestionIndex = 0;
      _isLoadingQuestions = false;
    });
  }

  void _selectAnswer(String answer) {
    setState(() {
      _userAnswers[_currentQuestionIndex] = answer;
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() => _currentQuestionIndex++);
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() => _currentQuestionIndex--);
    }
  }

  void _finishQuiz() {
    int correctAnswers = 0;
    final wordsInQuiz = <String>[];

    for (int i = 0; i < _questions.length; i++) {
      if (_userAnswers[i] == _questions[i].answer) {
        correctAnswers++;
      }
      wordsInQuiz.add(_questions[i].correctWord);
    }

    final result = QuizResult(
      date: DateTime.now(),
      totalQuestions: _questions.length,
      correctAnswers: correctAnswers,
      wordsInQuiz: wordsInQuiz,
    );

    _dbService.saveQuizResult(result);

    setState(() {
      _isQuizFinished = true;
      _quizResult = result;
    });
  }

  void _resetQuiz() {
    setState(() {
      _isQuizStarted = false;
      _isQuizFinished = false;
      _questions = [];
      _userAnswers = [];
      _currentQuestionIndex = 0;
      _selectedQuizSize = _dbService.getQuizSize();
    });
  }

  @override
  void initState() {
    super.initState();
    _selectedQuizSize = _dbService.getQuizSize();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Genel Test'),
        centerTitle: true,
      ),
      body: _isLoadingQuestions
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Sorular Claude AI tarafından üretiliyor...'),
                ],
              ),
            )
          : !_isQuizStarted
              ? _buildQuizSetup()
              : _isQuizFinished
                  ? _buildResults()
                  : _buildQuiz(),
    );
  }

  Widget _buildQuizSetup() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Genel Test',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.indigo.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Test Soru Sayısı: $_selectedQuizSize',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Ayarlardan değiştirebilirsin',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 16),
                Text(
                  '✓ Sorular Claude AI tarafından üretilir',
                  style: TextStyle(color: Colors.grey[700]),
                ),
                const SizedBox(height: 8),
                Text(
                  '✓ Her test için farklı sorular',
                  style: TextStyle(color: Colors.grey[700]),
                ),
                const SizedBox(height: 8),
                Text(
                  '✓ Profesyonel ve zorlu sorular',
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _startQuiz,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Teste Başla'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuiz() {
    if (_questions.isEmpty) {
      return const Center(child: Text('Soru yüklenemedi'));
    }

    final question = _questions[_currentQuestionIndex];
    final isAnswered = _userAnswers[_currentQuestionIndex].isNotEmpty;

    return Column(
      children: [
        LinearProgressIndicator(
          value: (_currentQuestionIndex + 1) / _questions.length,
          minHeight: 8,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Soru ${_currentQuestionIndex + 1}/${_questions.length}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 16),
                Text(
                  question.question,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                ...question.options.map((option) {
                  final isSelected = _userAnswers[_currentQuestionIndex] == option;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GestureDetector(
                      onTap: () => _selectAnswer(option),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.indigo : Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? Colors.indigo : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          option,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _currentQuestionIndex > 0 ? _previousQuestion : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                  ),
                  child: const Text('Geri'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _currentQuestionIndex < _questions.length - 1
                      ? _nextQuestion
                      : isAnswered
                          ? _finishQuiz
                          : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                  ),
                  child: Text(
                    _currentQuestionIndex < _questions.length - 1 ? 'İleri' : 'Tamamla',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResults() {
    final percentage = ((_quizResult!.correctAnswers / _quizResult!.totalQuestions) * 100).toStringAsFixed(1);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.indigo.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  'Test Bitti! 🎉',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  '$percentage%',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${_quizResult!.correctAnswers}/${_quizResult!.totalQuestions} Doğru',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _resetQuiz,
              icon: const Icon(Icons.refresh),
              label: const Text('Yeni Test'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}