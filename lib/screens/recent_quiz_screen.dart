// lib/screens/recent_quiz_screen.dart

import 'package:flutter/material.dart';
import 'package:english_word_app/services/database_service.dart';
import 'package:english_word_app/services/quiz_service.dart';
import 'package:english_word_app/models/word_model.dart';
import 'package:animate_do/animate_do.dart';

class RecentQuizScreen extends StatefulWidget {
  const RecentQuizScreen({Key? key}) : super(key: key);

  @override
  State<RecentQuizScreen> createState() => _RecentQuizScreenState();
}

class _RecentQuizScreenState extends State<RecentQuizScreen> {
  final DatabaseService _dbService = DatabaseService();
  final QuizService _quizService = QuizService();
  
  late List<QuizQuestion> _questions = [];
  late List<String> _userAnswers = [];
  int _currentQuestionIndex = 0;
  bool _isQuizStarted = false;
  bool _isQuizFinished = false;
  late QuizResult _quizResult;
  
  @override
  void initState() {
    super.initState();
  }
  
  void _startQuiz() {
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
    
    // Gözden geçirme sayısı düşük olan kelimeleri ön plana al
    words.sort((a, b) => a.reviewCount.compareTo(b.reviewCount));
    
    // Son 10 eklenen kelimeyi al
    final recentWords = words.take(10).toList();
    
    setState(() {
      _questions = _quizService.generateQuizQuestions(recentWords);
      _userAnswers = List.filled(_questions.length, '');
      _isQuizStarted = true;
      _currentQuestionIndex = 0;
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
    } else {
      _finishQuiz();
    }
  }
  
  void _finishQuiz() {
    final wordIds = _dbService.getAllWords().map((w) => w.id).toList();
    _quizResult = _quizService.createQuizResult(
      _questions,
      _userAnswers,
      wordIds,
    );
    
    _dbService.saveQuizResult(_quizResult);
    
    setState(() => _isQuizFinished = true);
  }
  
  @override
  Widget build(BuildContext context) {
    if (!_isQuizStarted) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Son Eklenen Kelime Testi'),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '🎯',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                const SizedBox(height: 24),
                Text(
                  'Son Eklenen Kelime Testi',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Son eklediğin kelimeleri test et ve öğrenme ilerlemenizi kontrol et.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _startQuiz,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Teste Başla'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    
    if (_isQuizFinished) {
      return _QuizResultScreen(result: _quizResult);
    }
    
    final currentQuestion = _questions[_currentQuestionIndex];
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test'),
        centerTitle: true,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                '${_currentQuestionIndex + 1}/${_questions.length}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (_currentQuestionIndex + 1) / _questions.length,
              minHeight: 4,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: FadeInUp(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      Text(
                        currentQuestion.question,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (currentQuestion.sentence != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            currentQuestion.sentence!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      const SizedBox(height: 32),
                      Text(
                        'Cevaplar:',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...currentQuestion.options.map((option) {
                        final isSelected = _userAnswers[_currentQuestionIndex] == option;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GestureDetector(
                            onTap: () => _selectAnswer(option),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF6366F1).withOpacity(0.2)
                                    : Colors.grey.withOpacity(0.05),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF6366F1)
                                      : Colors.grey.withOpacity(0.2),
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected
                                            ? const Color(0xFF6366F1)
                                            : Colors.grey,
                                      ),
                                      color: isSelected
                                          ? const Color(0xFF6366F1)
                                          : Colors.transparent,
                                    ),
                                    child: isSelected
                                        ? const Icon(
                                            Icons.check,
                                            size: 12,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      option,
                                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: isSelected
                                            ? const Color(0xFF6366F1)
                                            : null,
                                        fontWeight: isSelected ? FontWeight.w600 : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.2))),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _userAnswers[_currentQuestionIndex].isEmpty
                      ? null
                      : _nextQuestion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    _currentQuestionIndex == _questions.length - 1
                        ? 'Testi Bitir'
                        : 'Sonraki Soru',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizResultScreen extends StatelessWidget {
  final QuizResult result;

  const _QuizResultScreen({required this.result});

  @override
  Widget build(BuildContext context) {
    final percentage = (result.correctAnswers / result.totalQuestions * 100).toStringAsFixed(1);
    final isPassed = result.correctAnswers / result.totalQuestions >= 0.6;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Sonuçları'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeInUp(
                child: Text(
                  isPassed ? '🎉' : '📊',
                  style: const TextStyle(fontSize: 64),
                ),
              ),
              const SizedBox(height: 24),
              FadeInUp(
                delay: const Duration(milliseconds: 100),
                child: Text(
                  isPassed ? 'Tebrikler!' : 'Sonuç',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FadeInUp(
                delay: const Duration(milliseconds: 150),
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$percentage%',
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF6366F1),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${result.correctAnswers} / ${result.totalQuestions} doğru',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              FadeInUp(
                delay: const Duration(milliseconds: 200),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.home),
                    label: const Text('Ana Sayfaya Dön'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}