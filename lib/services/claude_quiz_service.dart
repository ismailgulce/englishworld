// lib/services/claude_quiz_service.dart

import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:english_word_app/models/word_model.dart';

class ClaudeQuizService {
  // API Key'i buraya yapıştır
  static const String CLAUDE_API_KEY = 
   String.fromEnvironment('CLAUDE_API_KEY');
  
  static Future<List<QuizQuestion>> generateQuizQuestionsWithClaude(
    List<WordModel> words
  ) async {
    try {
      // Soru için kelime bilgilerini hazırla
      String wordsInfo = '';
      for (var word in words) {
        wordsInfo += '''
Word: ${word.word}
Meanings: ${word.meanings.join(', ')}
Type: ${word.wordType}
Synonyms: ${word.synonyms.join(', ')}
---
''';
      }

      // Claude'a sor
      final response = await http.post(
        Uri.parse('https://api.anthropic.com/v1/messages'),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': CLAUDE_API_KEY,
        },
        body: jsonEncode({
          'model': 'claude-3-5-sonnet-20241022',
          'max_tokens': 2000,
          'messages': [
            {
              'role': 'user',
              'content': '''
Aşağıdaki İngilizce kelimeler için 5 adet çoktan seçmeli test sorusu yap. 

$wordsInfo

Sorular:
1. Kelime anlamı sorusu (What does the word mean?)
2. Cümlede kullanım sorusu (Which sentence uses the word correctly?)
3. Eş anlam sorusu (Which word is a synonym?)
4. Zıt anlam sorusu (Which word is opposite in meaning?)
5. Bağlam sorusu (In which context can this word be used?)

SADECE JSON formatında cevap ver, başka bir şey yazma:
{
  "questions": [
    {
      "question": "What does the word 'XXX' mean?",
      "options": ["Option A", "Option B", "Option C", "Option D"],
      "correctAnswer": "Option A",
      "word": "xxx"
    },
    ...
  ]
}

Seçenekler İngilizce olsun, çeşitli olsun, zor olsun!
'''
            }
          ]
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['content'][0]['text'] as String;
        
        // JSON parse et
        try {
          // JSON çıkart (bazen başında/sonunda text olabiliyor)
          final jsonMatch = content.indexOf('{');
          final jsonStr = content.substring(jsonMatch);
          final jsonData = jsonDecode(jsonStr) as Map<String, dynamic>;
          
          final questions = <QuizQuestion>[];
          for (var q in jsonData['questions'] as List) {
            final options = List<String>.from(q['options']);
            
            questions.add(QuizQuestion(
              id: q['word'] ?? '',
              questionType: 'multiple_choice',
              correctWord: q['correctAnswer'] ?? '',
              options: options,
              question: q['question'] ?? '',
              answer: q['correctAnswer'] ?? '',
            ));
          }
          
          return questions;
        } catch (e) {
          print('JSON Parse Error: $e, Content: $content');
          // Fallback: Basit sorulara geri dön
          return _generateFallbackQuestions(words);
        }
      } else {
        print('Claude API Error: ${response.statusCode}');
        print('Response: ${response.body}');
        return _generateFallbackQuestions(words);
      }
    } catch (e) {
      print('Claude Quiz Service Error: $e');
      return _generateFallbackQuestions(words);
    }
  }

  // API başarısız olursa fallback
  static List<QuizQuestion> _generateFallbackQuestions(List<WordModel> words) {
    final questions = <QuizQuestion>[];
    
    for (var word in words) {
      if (word.meanings.isNotEmpty && word.synonyms.isNotEmpty) {
        // Basit anlam sorusu
        questions.add(QuizQuestion(
          id: word.id,
          questionType: 'meaning',
          correctWord: word.word,
          options: [
            word.meanings[0],
            word.synonyms.isNotEmpty ? word.synonyms[0] : 'Other meaning',
            'Random meaning',
            'Different word'
          ],
          question: 'What is the meaning of "${word.word}"?',
          answer: word.meanings[0],
        ));
      }
    }
    
    return questions;
  }
}