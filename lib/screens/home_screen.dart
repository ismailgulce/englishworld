// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:english_word_app/services/database_service.dart';
import 'package:english_word_app/screens/daily_learning_screen.dart';
import 'package:english_word_app/screens/vocabulary_screen.dart';
import 'package:english_word_app/screens/recent_quiz_screen.dart';
import 'package:english_word_app/screens/comprehensive_quiz_screen.dart';
import 'package:english_word_app/screens/flashcard_screen.dart';
import 'package:english_word_app/screens/settings_screen.dart';
import 'package:english_word_app/screens/dictionary_screen.dart';
import 'package:english_word_app/screens/calendar_stats_screen.dart';
import 'package:english_word_app/screens/dictionary_screen.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _dbService = DatabaseService();
  int _totalWords = 0;
  int _wordsToday = 0;
  int _streak = 0;
  
  @override
  void initState() {
    super.initState();
    _loadStats();
  }
  
  void _loadStats() {
    setState(() {
      _totalWords = _dbService.getTotalWordsLearned();
      _wordsToday = _dbService.getWordsLearnedToday();
      _streak = _calculateStreak();
    });
  }
  
  int _calculateStreak() {
    final records = _dbService.getAllDailyRecords();
    if (records.isEmpty) return 0;
    
    records.sort((a, b) => b.date.compareTo(a.date));
    
    int streak = 0;
    DateTime lastDate = DateTime.now();
    
    for (final record in records) {
      final diff = lastDate.difference(record.date).inDays;
      if (diff == 0 || diff == 1) {
        streak++;
        lastDate = record.date;
      } else {
        break;
      }
    }
    
    return streak;
  }
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF6366F1),
                      const Color(0xFF8B5CF6),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Text(
                        '📚 English Master',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Her gün yeni kelimeler öğren',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Stats Cards
                  FadeInUp(
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Toplam Kelime',
                            value: _totalWords.toString(),
                            icon: '📖',
                            color: const Color(0xFF6366F1),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Bugün',
                            value: _wordsToday.toString(),
                            icon: '⭐',
                            color: const Color(0xFFF59E0B),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Günlük Seri',
                            value: _streak.toString(),
                            icon: '🔥',
                            color: const Color(0xFFEF4444),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Main Action Buttons
                  FadeInUp(
                    delay: const Duration(milliseconds: 100),
                    child: _ActionButton(
                      icon: '📚',
                      title: 'Günlük Kelime Öğren',
                      subtitle: 'Rasgele kelimeleri öğren ve havuzuna ekle',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const DailyLearningScreen()),
                        ).then((_) => _loadStats());
                      },
                      color: const Color(0xFF6366F1),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  FadeInUp(
                    delay: const Duration(milliseconds: 150),
                    child: _ActionButton(
                      icon: '📝',
                      title: 'Kelime Havuzu',
                      subtitle: 'Eklenen kelimelerini yönet ve incele',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const VocabularyScreen()),
                        ).then((_) => _loadStats());
                      },
                      color: const Color(0xFF8B5CF6),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: _ActionButton(
                      icon: '🎯',
                      title: 'Son Eklenen Test',
                      subtitle: 'Son eklenen kelimeleri test et',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RecentQuizScreen()),
                        ).then((_) => _loadStats());
                      },
                      color: const Color(0xFFF59E0B),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  FadeInUp(
                    delay: const Duration(milliseconds: 250),
                    child: _ActionButton(
                      icon: '🧠',
                      title: 'Genel Test',
                      subtitle: 'Tüm kelimelerle çoktan seçmeli test',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ComprehensiveQuizScreen()),
                        ).then((_) => _loadStats());
                      },
                      color: const Color(0xFFEC4899),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  FadeInUp(
                    delay: const Duration(milliseconds: 300),
                    child: _ActionButton(
                      icon: '🎴',
                      title: 'Flashcard',
                      subtitle: 'Kelimeleri flashcard ile tekrar et',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const FlashcardScreen()),
                        ).then((_) => _loadStats());
                      },
                      color: const Color(0xFF10B981),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  FadeInUp(
                    delay: const Duration(milliseconds: 350),
                    child: _ActionButton(
                      icon: '📅',
                      title: 'İstatistikler',
                      subtitle: 'Öğrenme takvimi ve istatistiklerini görüntüle',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => CalendarStatsScreen()),
                        ).then((_) => _loadStats());
                      },
                      color: const Color(0xFF14B8A6),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  FadeInUp(
                    delay: const Duration(milliseconds: 350),
                    child: _ActionButton(
                      icon: '📖',
                      title: 'Sözlük',
                      subtitle: 'Kelime ara ve öğren',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => DictionaryScreen()),
                        ).then((_) => _loadStats());
                      },
                      color: const Color(0xFFEC4899),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: _ActionButton(
                      icon: '⚙️',
                      title: 'Ayarlar',
                      subtitle: 'Günlük kelime miktarını ayarla',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => SettingsScreen()),
                        ).then((_) => _loadStats());
                      },
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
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

class _ActionButton extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color color;

  const _ActionButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: color.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(12),
            color: color.withOpacity(0.05),
          ),
          child: Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 32)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: color, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}