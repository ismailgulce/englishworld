// lib/services/free_dictionary_service.dart

import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:english_word_app/models/word_model.dart';

class FreeDictionaryService {
  static Future<WordModel?> getWord(String word) async {
    try {
      final response = await http.get(
        Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/${word.toLowerCase()}'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        
        if (data.isEmpty) return null;

        final wordData = data[0];
        final meanings = <String>[];
        final sentences = <ExampleSentence>[];
        final synonyms = <String>{};
        
        String pronunciation = '';
        String wordType = '';

        // Pronunciation
        if (wordData['phonetic'] != null) {
          pronunciation = wordData['phonetic'];
        }

        // Meanings ve definitions
        if (wordData['meanings'] != null && (wordData['meanings'] as List).isNotEmpty) {
          wordType = wordData['meanings'][0]['partOfSpeech'] ?? 'Noun';
          
          for (var meaning in wordData['meanings']) {
            // Definitions
            if (meaning['definitions'] != null) {
              for (var def in meaning['definitions']) {
                if (def['definition'] != null) {
                  meanings.add(def['definition']);
                }
                
                // Example sentences
                if (def['example'] != null && sentences.length < 4) {
                  sentences.add(ExampleSentence(
                    english: def['example'],
                    turkish: 'Çeviriliyor...', // Başlangıçta placeholder
                  ));
                }
              }
            }
            
            // Synonyms
            if (meaning['synonyms'] != null) {
              for (var syn in meaning['synonyms']) {
                if (synonyms.length < 5) {
                  synonyms.add(syn);
                }
              }
            }
          }
        }

        // Eğer yeterli örnek yoksa, boş examples ekle
        while (sentences.length < 3) {
          sentences.add(ExampleSentence(
            english: 'Example not available',
            turkish: 'Örnek mevcut değil',
          ));
        }

        return WordModel(
          id: '',
          word: word,
          meanings: meanings.isNotEmpty ? meanings : ['No definition found'],
          exampleSentences: sentences,
          pronunciation: pronunciation,
          wordType: wordType,
          synonyms: synonyms.toList(),
        );
      }
      
      return null;
    } catch (e) {
      print('FreeDictionary Error: $e');
      return null;
    }
  }
}