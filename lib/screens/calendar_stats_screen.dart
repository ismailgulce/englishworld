// lib/screens/calendar_stats_screen.dart

import 'package:flutter/material.dart';
import 'package:english_word_app/services/database_service.dart';
import 'package:english_word_app/models/word_model.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class CalendarStatsScreen extends StatefulWidget {
  const CalendarStatsScreen({Key? key}) : super(key: key);

  @override
  State<CalendarStatsScreen> createState() => _CalendarStatsScreenState();
}

class _CalendarStatsScreenState extends State<CalendarStatsScreen> {
  final DatabaseService _dbService = DatabaseService();
  
  late DateTime _selectedDay;
  late DateTime _focusedDay;
  late Map<DateTime, int> _wordsLearnedByDate;
  late List<QuizResult> _allQuizResults;
  
  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _focusedDay = DateTime.now();
    _loadStats();
  }
  
  void _loadStats() {
    setState(() {
      _wordsLearnedByDate = _dbService.getWordsLearnedByDate();
      _allQuizResults = _dbService.getAllQuizResults();
    });
  }
  
  int _getWordsForDate(DateTime date) {
    final dateKey = DateTime(date.year, date.month, date.day);
    return _wordsLearnedByDate[dateKey] ?? 0;
  }
  
  @override
  Widget build(BuildContext context) {
    final selectedDayWords = _getWordsForDate(_selectedDay);
    final totalWords = _dbService.getTotalWordsLearned();
    final averageWordsPerDay = _wordsLearnedByDate.isEmpty
        ? 0
        : _wordsLearnedByDate.values.reduce((a, b) => a + b) /
            _wordsLearnedByDate.length;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('İstatistikler'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Cards
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Toplam Kelime',
                    value: totalWords.toString(),
                    icon: '📚',
                    color: const Color(0xFF6366F1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: 'Ortalama/Gün',
                    value: averageWordsPerDay.toStringAsFixed(1),
                    icon: '📊',
                    color: const Color(0xFFF59E0B),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Test Statistics
            if (_allQuizResults.isNotEmpty) ...[
              Container(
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
                      '📈 Test İstatistikleri',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTestStats(),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
            
            // Calendar
            Text(
              '📅 Takvim',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (context, day, focusedDay) {
                    final words = _getWordsForDate(day);
                    if (words == 0) {
                      return Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text('${day.day}'),
                        ),
                      );
                    }
                    
                    return Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF6366F1).withOpacity(0.3),
                        border: Border.all(
                          color: const Color(0xFF6366F1),
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${day.day}', style: const TextStyle(fontSize: 12)),
                            Text(
                              words.toString(),
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF6366F1),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  selectedBuilder: (context, day, focusedDay) {
                    return Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF6366F1),
                      ),
                      child: Center(
                        child: Text(
                          '${day.day}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Selected Day Details
            Container(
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
                    'Seçilen Gün: ${DateFormat('dd MMMM yyyy', 'tr_TR').format(_selectedDay)}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Öğrenilen Kelime:',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        selectedDayWords.toString(),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: const Color(0xFF10B981),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
  
  Widget _buildTestStats() {
    final recentResults = _allQuizResults.length > 10
        ? _allQuizResults.sublist(_allQuizResults.length - 10)
        : _allQuizResults;
    
    final totalTests = _allQuizResults.length;
    final totalQuestions = _allQuizResults.fold<int>(
      0,
      (sum, result) => sum + result.totalQuestions,
    );
    final totalCorrect = _allQuizResults.fold<int>(
      0,
      (sum, result) => sum + result.correctAnswers,
    );
    final averageScore = totalQuestions == 0
        ? 0.0
        : (totalCorrect / totalQuestions) * 100;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _QuizStatRow(
          label: 'Yapılan Test',
          value: '$totalTests',
        ),
        _QuizStatRow(
          label: 'Toplam Soru',
          value: '$totalQuestions',
        ),
        _QuizStatRow(
          label: 'Doğru Cevap',
          value: '$totalCorrect',
        ),
        _QuizStatRow(
          label: 'Ortalama Başarı',
          value: '${averageScore.toStringAsFixed(1)}%',
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _QuizStatRow extends StatelessWidget {
  final String label;
  final String value;

  const _QuizStatRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF6366F1),
            ),
          ),
        ],
      ),
    );
  }
}