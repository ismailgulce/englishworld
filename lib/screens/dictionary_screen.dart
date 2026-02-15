// lib/screens/dictionary_screen.dart

import 'package:flutter/material.dart';
import 'package:english_word_app/services/database_service.dart';
import 'package:english_word_app/services/free_dictionary_service.dart';
import 'package:english_word_app/services/translation_service.dart';
import 'package:english_word_app/services/tts_service.dart';
import 'package:english_word_app/models/word_model.dart';

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({Key? key}) : super(key: key);

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  final DatabaseService _dbService = DatabaseService();
  final TTSService _ttsService = TTSService();
  final TextEditingController _searchController = TextEditingController();
  
  WordModel? _searchedWord;
  bool _isSearching = false;
  bool _isInVocabulary = false;
  bool _isTranslating = false;
  Map<int, String> _translationsSentences = {};
  Map<int, String> _translationsMeanings = {};
  
  void _searchWord() async {
    final word = _searchController.text.trim().toLowerCase();
    
    if (word.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen bir kelime gir'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    
    setState(() => _isSearching = true);
    _translationsSentences.clear();
    _translationsMeanings.clear();
    
    // Free Dictionary API'dan kelime çek
    final result = await FreeDictionaryService.getWord(word);
    
    if (result != null) {
      setState(() => _searchedWord = result);
      _isInVocabulary = _dbService.wordExists(result.word);
      
      // Cümleler ve anlamlar arka planda çevriliyor
      _translateSentences();
      _translateMeanings();
    } else {
      setState(() => _searchedWord = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Kelime bulunamadı'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
    
    setState(() => _isSearching = false);
  }
  
  void _translateSentences() async {
    if (_searchedWord == null) return;
    
    for (int i = 0; i < _searchedWord!.exampleSentences.length; i++) {
      final turkish = await TranslationService.translateToTurkish(
        _searchedWord!.exampleSentences[i].english
      );
      
      if (mounted) {
        setState(() {
          _translationsSentences[i] = turkish;
        });
      }
    }
  }

  void _translateMeanings() async {
    if (_searchedWord == null) return;
    
    setState(() => _isTranslating = true);
    
    for (int i = 0; i < _searchedWord!.meanings.length; i++) {
      final turkish = await TranslationService.translateToTurkish(
        _searchedWord!.meanings[i]
      );
      
      if (mounted) {
        setState(() {
          _translationsMeanings[i] = turkish;
        });
      }
    }
    
    setState(() => _isTranslating = false);
  }
  
  void _addToVocabulary() async {
    if (_searchedWord == null) return;
    
    // Tüm çeviriler yüklendi mi kontrol et
    if (_translationsMeanings.length < _searchedWord!.meanings.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⏳ Çeviriler hala yükleniyor, lütfen bekle...'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    
    // Çevirilerle birlikte kaydet - ANLAMLAR için
    for (int i = 0; i < _searchedWord!.meanings.length; i++) {
      if (_translationsMeanings.containsKey(i)) {
        // Türkçe çevirisi ile değiştir
        _searchedWord!.meanings[i] = _translationsMeanings[i]!;
      }
    }
    
    // Çevirilerle birlikte kaydet - CÜMLELER için
    for (int i = 0; i < _searchedWord!.exampleSentences.length; i++) {
      if (_translationsSentences.containsKey(i)) {
        _searchedWord!.exampleSentences[i].turkish = _translationsSentences[i]!;
      }
    }
    
    if (!_dbService.wordExists(_searchedWord!.word)) {
      _dbService.addWord(_searchedWord!);
      setState(() => _isInVocabulary = true);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ "${_searchedWord!.word}" Türkçe anlamlarıyla eklendi!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
  
  void _pronounceWord(String word) {
    _ttsService.speak(word);
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sözlük'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search
            TextField(
              controller: _searchController,
              onSubmitted: (_) => _searchWord(),
              decoration: InputDecoration(
                hintText: 'Kelime ara (İngilizce)...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchedWord = null);
                        },
                      )
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            
            const SizedBox(height: 12),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSearching ? null : _searchWord,
                icon: const Icon(Icons.search),
                label: _isSearching
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Text('ARA'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Result
            if (_searchedWord != null) ...[
              Text(
                _searchedWord!.word.toUpperCase(),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
              
              const SizedBox(height: 8),
              
              if (_searchedWord!.pronunciation.isNotEmpty)
                ElevatedButton.icon(
                  onPressed: () => _pronounceWord(_searchedWord!.word),
                  icon: const Icon(Icons.volume_up),
                  label: Text(_searchedWord!.pronunciation),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo.withOpacity(0.1),
                    foregroundColor: Colors.indigo,
                  ),
                ),
              
              const SizedBox(height: 12),
              
              Chip(label: Text(_searchedWord!.wordType)),
              
              const SizedBox(height: 20),
              
              // Anlamlar (SADECE TÜRKÇE)
              if (_searchedWord!.meanings.isNotEmpty) ...[
                Text(
                  'Anlamlar:',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _searchedWord!.meanings
                        .asMap()
                        .entries
                        .map((e) {
                          int idx = e.key;
                          String trMeaning = _translationsMeanings[idx] ?? 'Çeviriliyor...';
                          
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${idx + 1}. ',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF6366F1),
                                  ),
                                ),
                                Expanded(
                                  child: trMeaning == 'Çeviriliyor...'
                                      ? Row(
                                          children: [
                                            SizedBox(
                                              width: 12,
                                              height: 12,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 1.5,
                                                valueColor: AlwaysStoppedAnimation(Colors.grey[500]!),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Çeviriliyor...',
                                              style: TextStyle(
                                                color: Colors.grey[500],
                                                fontStyle: FontStyle.italic,
                                              ),
                                            ),
                                          ],
                                        )
                                      : Text(
                                          trMeaning,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          );
                        })
                        .toList(),
                  ),
                ),
                const SizedBox(height: 20),
              ],
              
              // Örnek Cümleler
              if (_searchedWord!.exampleSentences.isNotEmpty) ...[
                Text(
                  'Örnek Cümleler:',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ..._searchedWord!.exampleSentences.asMap().entries.map((e) {
                  int idx = e.key;
                  var sent = e.value;
                  String turkish = _translationsSentences[idx] ?? 'Çeviriliyor...';
                  bool isTranslating = turkish == 'Çeviriliyor...';
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[800],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            sent.english,
                            style: const TextStyle(
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (isTranslating)
                          Row(
                            children: [
                              SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1,
                                  valueColor: AlwaysStoppedAnimation(Colors.grey[600]!),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Çeviriliyor...',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          )
                        else
                          Text(
                            turkish,
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                  );
                }).toList(),
                const SizedBox(height: 20),
              ],
              
              // Eş Anlamlar
              if (_searchedWord!.synonyms.isNotEmpty) ...[
                Text(
                  'Eş Anlamlar:',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _searchedWord!.synonyms
                      .map((syn) => Chip(label: Text(syn)))
                      .toList(),
                ),
                const SizedBox(height: 20),
              ],
              
              // Butonlar
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _pronounceWord(_searchedWord!.word),
                      icon: const Icon(Icons.volume_up),
                      label: const Text('Sesli'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: (_isInVocabulary || _isTranslating) 
                          ? null 
                          : _addToVocabulary,
                      icon: const Icon(Icons.add),
                      label: Text(
                        _isInVocabulary 
                            ? 'Eklendi' 
                            : _isTranslating 
                                ? 'Çeviriliyor...' 
                                : 'Ekle'
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (!_isSearching)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      const Text('🔍', style: TextStyle(fontSize: 48)),
                      const SizedBox(height: 16),
                      Text('Bir kelime ara',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(
                        'İngilizce bir kelime yazıp ARA tuşuna bas',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}