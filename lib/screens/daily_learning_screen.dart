// lib/screens/daily_learning_screen.dart

import 'package:flutter/material.dart';
import 'package:english_word_app/services/database_service.dart';
import 'package:english_word_app/services/word_data_service.dart';
import 'package:english_word_app/services/tts_service.dart';
import 'package:english_word_app/models/word_model.dart';
import 'package:animate_do/animate_do.dart';

class DailyLearningScreen extends StatefulWidget {
  const DailyLearningScreen({Key? key}) : super(key: key);

  @override
  State<DailyLearningScreen> createState() => _DailyLearningScreenState();
}

class _DailyLearningScreenState extends State<DailyLearningScreen> {
  final DatabaseService _dbService = DatabaseService();
  final WordDataService _wordService = WordDataService();
  final TTSService _ttsService = TTSService();
  
  late List<WordModel> _todayWords = [];
  int _currentIndex = 0;
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadTodayWords();
  }
  
  void _loadTodayWords() {
    setState(() => _isLoading = true);
    
    final dailyCount = _dbService.getDailyWordCount();
    _todayWords = _wordService.getRandomWords(dailyCount);
    
    setState(() => _isLoading = false);
  }
  
  void _addWordToVocabulary(WordModel word) {
    if (!_dbService.wordExists(word.word)) {
      _dbService.addWord(word);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ "${word.word}" kelime havuzuna eklendi!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✗ "${word.word}" zaten kelime havuzunda var!'),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 2),
        ),
      );
    }
    
    setState(() {});
  }
  
  void _pronounceWord(String word) {
    _ttsService.speak(word);
  }
  
  bool _isWordInVocabulary(WordModel word) {
    return _dbService.wordExists(word.word);
  }
  
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Günlük Kelime Öğren'),
          centerTitle: true,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    
    if (_todayWords.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Günlük Kelime Öğren'),
          centerTitle: true,
        ),
        body: Center(
          child: Text('Daha kelime yok'),
        ),
      );
    }
    
    final currentWord = _todayWords[_currentIndex];
    final isInVocabulary = _isWordInVocabulary(currentWord);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Günlük Kelime Öğren'),
        centerTitle: true,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                '${_currentIndex + 1}/${_todayWords.length}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress bar
            LinearProgressIndicator(
              value: (_currentIndex + 1) / _todayWords.length,
              minHeight: 4,
            ),
            
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: FadeInUp(
                    child: Column(
                      children: [
                        // Word Title
                        Text(
                          currentWord.word.toUpperCase(),
                          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF6366F1),
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Pronunciation Button
                        ElevatedButton.icon(
                          onPressed: () => _pronounceWord(currentWord.word),
                          icon: const Icon(Icons.volume_up),
                          label: Text(currentWord.pronunciation),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6366F1).withOpacity(0.1),
                            foregroundColor: const Color(0xFF6366F1),
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Word Type
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFF59E0B),
                              width: 0.5,
                            ),
                          ),
                          child: Text(
                            currentWord.wordType,
                            style: const TextStyle(
                              color: Color(0xFFF59E0B),
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Meanings
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6366F1).withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF6366F1).withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Anlamlar:',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ...currentWord.meanings.map((meaning) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('• ', style: TextStyle(fontSize: 16)),
                                    Expanded(child: Text(meaning)),
                                  ],
                                ),
                              )),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Example Sentences
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF8B5CF6).withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF8B5CF6).withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Örnek Cümleler:',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ...currentWord.exampleSentences.map((sentence) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        sentence.english,
                                        style: const TextStyle(
                                          fontStyle: FontStyle.italic,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      sentence.turkish,
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Synonyms
                        if (currentWord.synonyms.isNotEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF10B981).withOpacity(0.2),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Eş Anlamlar:',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: currentWord.synonyms.map((synonym) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF10B981).withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: const Color(0xFF10B981),
                                          width: 0.5,
                                        ),
                                      ),
                                      child: Text(
                                        synonym,
                                        style: const TextStyle(
                                          color: Color(0xFF10B981),
                                          fontWeight: FontWeight.w500,
                                          fontSize: 12,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            // Bottom Navigation Buttons
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.2))),
              ),
              child: Column(
                children: [
                  // Add to Vocabulary Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isInVocabulary ? null : () => _addWordToVocabulary(currentWord),
                      icon: const Icon(Icons.add),
                      label: Text(
                        isInVocabulary ? '✓ Kelime Havuzunda Var' : 'Kelime Havuzuna Ekle',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isInVocabulary
                            ? Colors.grey
                            : const Color(0xFF6366F1),
                        disabledBackgroundColor: Colors.grey.withOpacity(0.5),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Navigation Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _currentIndex > 0
                              ? () => setState(() => _currentIndex--)
                              : null,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text('← Önceki'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _currentIndex < _todayWords.length - 1
                              ? () => setState(() => _currentIndex++)
                              : null,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            backgroundColor: const Color(0xFF6366F1),
                          ),
                          child: const Text('Sonraki →'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}