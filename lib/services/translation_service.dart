// lib/services/translation_service.dart

import 'package:http/http.dart' as http;
import 'dart:convert';

class TranslationService {
  // Google Translate Web API (Ücretsiz, no API key needed)
  static Future<String> translateToTurkish(String text) async {
    if (text.isEmpty) return '';
    
    try {
      // Google Translate'i kullan (JSON-RPC arayüzü)
      final url = Uri.parse('https://translate.googleapis.com/translate_a/element.js?cb=googleTranslateElementInit');
      
      // Alternatif: Mymemory API (daha stabil)
      final response = await http.get(
        Uri.parse(
          'https://api.mymemory.translated.net/get?q=${Uri.encodeComponent(text)}&langpair=en|tr'
        ),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          final translated = data['responseData']['translatedText'] as String;
          
          // HTML entity decode et
          String decoded = _decodeHtmlEntities(translated);
          
          if (decoded.isNotEmpty && decoded != text) {
            return decoded;
          }
        } catch (e) {
          print('JSON Parse Error: $e');
        }
      }
      
      // Fallback: Google's simple translate API
      return await _googleSimpleTranslate(text);
    } catch (e) {
      print('Translation Error: $e');
      // Son fallback: orijinali dön
      return text;
    }
  }

  // Google'ın basit çeviri API'ı
  static Future<String> _googleSimpleTranslate(String text) async {
    try {
      // Bu URL doğrudan HTML döner, parse etmeliyiz
      final response = await http.get(
        Uri.parse(
          'https://translate.googleapis.com/translate_a/single?client=gtx&sl=en&tl=tr&dt=t&q=${Uri.encodeComponent(text)}'
        ),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        // Yanıt formatı: [[[translated_text, original_text, null, null, 0]],...]
        try {
          final data = jsonDecode(response.body);
          if (data is List && data.isNotEmpty) {
            final translated = data[0][0][0][0] as String;
            return translated.isNotEmpty ? translated : text;
          }
        } catch (e) {
          print('Google Simple Translate Error: $e');
        }
      }
    } catch (e) {
      print('Google Simple Translate Exception: $e');
    }
    
    return text;
  }

  // HTML Entity'leri decode et
  static String _decodeHtmlEntities(String text) {
    return text
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ');
  }

  // Birden fazla text'i çevir
  static Future<List<String>> translateMultiple(List<String> texts) async {
    final results = <String>[];
    
    for (final text in texts) {
      final translated = await translateToTurkish(text);
      results.add(translated);
      
      // Rate limit'i aşmamak için bekle
      await Future.delayed(const Duration(milliseconds: 200));
    }
    
    return results;
  }
}