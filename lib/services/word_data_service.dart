// lib/services/word_data_service.dart

import 'package:english_word_app/models/word_model.dart';
import 'dart:math';

class WordDataService {
  static final WordDataService _instance = WordDataService._internal();
  
  factory WordDataService() {
    return _instance;
  }
  
  WordDataService._internal();
  
  // Geniş kelime veri tabanı
  final Map<String, Map<String, dynamic>> wordDatabase = {
    'serendipity': {
      'meanings': [
        'Tesadüfi bir şekilde iyi bir şey bulma veya keşfetme',
        'Şansla ortaya çıkan mutlu bir olay',
        'Beklenmedik bir şekilde aranan şeyi bulma'
      ],
      'pronunciation': '/ˌserənˈdɪpɪti/',
      'wordType': 'Noun (İsim)',
      'sentences': [
        {
          'en': 'Finding that old photo was pure serendipity.',
          'tr': 'O eski fotoğrafı bulma tamamen tesadüflüydü.'
        },
        {
          'en': 'Sometimes the best discoveries happen by serendipity rather than planning.',
          'tr': 'Bazen en iyi keşifler planlama yerine tesadüf eseri gerçekleşir.'
        },
        {
          'en': 'It was serendipity that led me to meet my best friend.',
          'tr': 'En iyi arkadaşımla tanışmam tesadüfi bir olayın sonucuydu.'
        },
        {
          'en': 'By sheer serendipity, I stumbled upon the solution.',
          'tr': 'Tamamen tesadüf eseri, çözümü buldum.'
        }
      ],
      'synonyms': ['luck', 'chance', 'fortune', 'providence']
    },
    'ephemeral': {
      'meanings': [
        'Çok kısa ömürlü olan, çabuk geçici',
        'Sadece bir gün veya çok kısa bir süre boyunca var olan',
        'Kalıcı olmayan, geçici'
      ],
      'pronunciation': '/ɪˈfɛmərəl/',
      'wordType': 'Adjective (Sıfat)',
      'sentences': [
        {
          'en': 'The beauty of cherry blossoms is ephemeral, lasting only a few weeks.',
          'tr': 'Kiraz çiçeklerinin güzelliği geçici, sadece birkaç hafta dayanıyor.'
        },
        {
          'en': 'Social media trends are often ephemeral, forgotten within days.',
          'tr': 'Sosyal medya trendleri sık sık geçici, günler içinde unutuluyor.'
        },
        {
          'en': 'The ephemeral nature of childhood makes us cherish these moments.',
          'tr': 'Çocukluğun geçici doğası bu anları değerli kılmaktadır.'
        },
        {
          'en': 'Though ephemeral, those memories will stay with me forever.',
          'tr': 'Geçici olmasına rağmen, o anılar benimle sonsuza kadar kalacak.'
        }
      ],
      'synonyms': ['temporary', 'fleeting', 'transient', 'momentary']
    },
    'eloquent': {
      'meanings': [
        'İyi konuşan, dikkat çekici bir şekilde ifade eden',
        'Güzel ve etkileyici bir şekilde konuşabilen',
        'Duyguları ve düşünceleri etkili bir şekilde ifade eden'
      ],
      'pronunciation': '/ˈɛləkwənt/',
      'wordType': 'Adjective (Sıfat)',
      'sentences': [
        {
          'en': 'The speaker gave an eloquent speech that moved the entire audience.',
          'tr': 'Konuşmacı tüm seyircileri etkileyen etkili bir konuşma yaptı.'
        },
        {
          'en': 'Her silence was more eloquent than any words could be.',
          'tr': 'Onun sessizliği hiçbir söz söylenmekten daha etkili konuşuyordu.'
        },
        {
          'en': 'Through his eloquent writing, he inspired millions of readers.',
          'tr': 'Onun etkili yazıları aracılığıyla milyonları okuyucuyu ilham verdi.'
        },
        {
          'en': 'An eloquent plea for justice resonated with the crowd.',
          'tr': 'Adalet için etkili bir çağrı kalabalığın kalbine indi.'
        }
      ],
      'synonyms': ['articulate', 'fluent', 'expressive', 'persuasive']
    },
    'ubiquitous': {
      'meanings': [
        'Her yerde bulunan, her zaman ve her yerde hazır bulunan',
        'Evrensel olarak mevcut olan',
        'Yaygın olarak ve sıklıkla görülen'
      ],
      'pronunciation': '/juːˈbɪkwɪtəs/',
      'wordType': 'Adjective (Sıfat)',
      'sentences': [
        {
          'en': 'Smartphones have become ubiquitous in modern society.',
          'tr': 'Akıllı telefonlar modern toplumda her yerde bulunur hale geldi.'
        },
        {
          'en': 'The ubiquitous presence of social media affects our daily lives.',
          'tr': 'Sosyal medyanın her yerde bulunması günlük yaşamımızı etkiliyor.'
        },
        {
          'en': 'Coffee shops are now ubiquitous in every major city.',
          'tr': 'Kahve dükkanları artık her büyük şehirde her yerde bulunuyor.'
        },
        {
          'en': 'The ubiquitous influence of technology cannot be ignored.',
          'tr': 'Teknolojinin her yerde bulunan etkisi göz ardı edilemez.'
        }
      ],
      'synonyms': ['omnipresent', 'pervasive', 'universal', 'widespread']
    },
    'meticulous': {
      'meanings': [
        'Çok dikkatli ve detay odaklı olan, hassas çalışan',
        'Titiz ve özen gösterilmiş şekilde yapılan',
        'En küçük ayrıntılara bile dikkat eden'
      ],
      'pronunciation': '/məˈtɪkjələs/',
      'wordType': 'Adjective (Sıfat)',
      'sentences': [
        {
          'en': 'The surgeon performed a meticulous operation that saved the patient\'s life.',
          'tr': 'Cerrah hasta hayatını kurtaran titiz bir operasyon gerçekleştirdi.'
        },
        {
          'en': 'Her meticulous attention to detail made her an excellent teacher.',
          'tr': 'Onun ayrıntılara dikkat etmesi onu mükemmel bir öğretmen yaptı.'
        },
        {
          'en': 'The artist\'s meticulous brushwork was evident in every painting.',
          'tr': 'Sanatçının titiz fırça tekniği her resimde açıkça görülüyordu.'
        },
        {
          'en': 'A meticulous researcher spends years perfecting their work.',
          'tr': 'Titiz bir araştırmacı çalışmalarını mükemmelleştirmek için yıllar harcar.'
        }
      ],
      'synonyms': ['careful', 'precise', 'thorough', 'scrupulous']
    },
    'nostalgia': {
      'meanings': [
        'Geçmiş zamanları ve geçmiş deneyimleri ne kadar da özlemle hatırlama',
        'Eski günlerin geri gelmesini dileyen özlem ve hüzün duygusu',
        'Geçmiş için olan duygusal bağlılık'
      ],
      'pronunciation': '/nɑːˈstældʒə/',
      'wordType': 'Noun (İsim)',
      'sentences': [
        {
          'en': 'Listening to old songs filled me with nostalgia for my childhood.',
          'tr': 'Eski şarkıları dinlemek beni çocukluğumun özlemiyle doldurdu.'
        },
        {
          'en': 'The vintage store was full of items that sparked nostalgia in visitors.',
          'tr': 'Antika mağazası ziyaretçilerde nostalji duygusunu uyandıran eşyalarla doluydu.'
        },
        {
          'en': 'A wave of nostalgia hit me when I returned to my hometown.',
          'tr': 'Memleketim dönüştüğümde nostalji dalgası beni vurdu.'
        },
        {
          'en': 'The movie director masterfully captured the nostalgia of the 1980s.',
          'tr': 'Film yönetmeni 1980\'lerin nostalji duygusunu ustaca aktardı.'
        }
      ],
      'synonyms': ['longing', 'yearning', 'sentimentality', 'wistfulness']
    },
    'pragmatic': {
      'meanings': [
        'Teoriden çok pratik ve somut sonuçlara odaklanan',
        'Fiili sonuçlar esas alınan, uygulamaya yönelik',
        'İdeal olmayan ancak işe yarar çözümleri tercih eden'
      ],
      'pronunciation': '/præɡˈmætɪk/',
      'wordType': 'Adjective (Sıfat)',
      'sentences': [
        {
          'en': 'We need a pragmatic approach to solve this problem efficiently.',
          'tr': 'Bu sorunu verimli bir şekilde çözmek için pratik bir yaklaşıma ihtiyacımız var.'
        },
        {
          'en': 'The pragmatic solution involved compromising on both sides.',
          'tr': 'Pratik çözüm her iki tarafın da ödün vermesini içeriyordu.'
        },
        {
          'en': 'Rather than romantic ideals, she took a pragmatic view of relationships.',
          'tr': 'Romantik idealler yerine, o ilişkiler hakkında pratik bir bakış açısı aldı.'
        },
        {
          'en': 'A pragmatic businessman always considers the bottom line.',
          'tr': 'Pratik bir işletmeci her zaman sonucu düşünür.'
        }
      ],
      'synonyms': ['practical', 'realistic', 'sensible', 'matter-of-fact']
    },
    'exacerbate': {
      'meanings': [
        'Kötü bir durumu veya sorunu daha kötü yapmak',
        'Bir sorunu daha şiddetli hale getirmek',
        'Çatışmayı veya gerilimi artırmak'
      ],
      'pronunciation': '/ɪɡˈzæsərbeɪt/',
      'wordType': 'Verb (Fiil)',
      'sentences': [
        {
          'en': 'Adding more pressure will only exacerbate the situation.',
          'tr': 'Daha fazla baskı eklemek durumu sadece kötüleştirecektir.'
        },
        {
          'en': 'Lack of communication can exacerbate misunderstandings between people.',
          'tr': 'İletişim eksikliği insanlar arasındaki yanlış anlaşılmaları artırabilir.'
        },
        {
          'en': 'The hot weather exacerbated his health problems.',
          'tr': 'Sıcak hava onun sağlık sorunlarını kötüleştirdi.'
        },
        {
          'en': 'Poor economic policies exacerbated the financial crisis.',
          'tr': 'Kötü ekonomik politikalar finansal krizi daha kötü hale getirdi.'
        }
      ],
      'synonyms': ['worsen', 'aggravate', 'intensify', 'deteriorate']
    },
    'benevolent': {
      'meanings': [
        'Kibar, iyiliksever, yardımsever hissi gösteren',
        'İyi niyet ve merhamet gösterilmiş şekilde',
        'Başkalarının iyiliğini isteyen'
      ],
      'pronunciation': '/bəˈnɛvələnt/',
      'wordType': 'Adjective (Sıfat)',
      'sentences': [
        {
          'en': 'The benevolent millionaire donated millions to charity.',
          'tr': 'İyiliksever milyarder hayırseverliğe milyonlar bağışladı.'
        },
        {
          'en': 'Her benevolent smile put everyone at ease.',
          'tr': 'Onun iyiliksever gülüşü herkesi rahatırlattı.'
        },
        {
          'en': 'Under the benevolent rule of the king, the kingdom flourished.',
          'tr': 'Kralın iyiliksever yönetimi altında krallık gelişti.'
        },
        {
          'en': 'The benevolent teacher always went the extra mile for her students.',
          'tr': 'İyiliksever öğretmen öğrencileri için her zaman fazlasını yaptı.'
        }
      ],
      'synonyms': ['kind', 'generous', 'charitable', 'compassionate']
    },
    'ambiguous': {
      'meanings': [
        'Birden çok anlama gelebilen, belirli olmayan',
        'Çıkarsı ya da karışık bir şekilde ifade edilen',
        'Anlaşılması belirsiz olan'
      ],
      'pronunciation': '/æmˈbɪɡjuəs/',
      'wordType': 'Adjective (Sıfat)',
      'sentences': [
        {
          'en': 'His ambiguous response left everyone confused about his true intentions.',
          'tr': 'Onun belirsiz cevabı herkesi gerçek niyetleri konusunda karıştırdı.'
        },
        {
          'en': 'The instructions were so ambiguous that nobody could follow them correctly.',
          'tr': 'Talimatlar o kadar belirsizdi ki kimse onları doğru şekilde takip edemedi.'
        },
        {
          'en': 'That painting has an ambiguous meaning that each viewer interprets differently.',
          'tr': 'O tablo her izleyicinin farklı şekilde yorumladığı belirsiz bir anlamı var.'
        },
        {
          'en': 'The politician gave an ambiguous statement to avoid taking a clear stance.',
          'tr': 'Politikacı net bir duruş almaktan kaçınmak için belirsiz bir beyanda bulundu.'
        }
      ],
      'synonyms': ['unclear', 'vague', 'obscure', 'equivocal']
    },
    'catalyst': {
      'meanings': [
        'Değişimin başlamasına neden olan bir şey veya kişi',
        'Bir olay veya olaylar dizisini tetikleyen faktör',
        'Kimyada bir reaksiyonu hızlandıran madde'
      ],
      'pronunciation': '/ˈkætəlɪst/',
      'wordType': 'Noun (İsim)',
      'sentences': [
        {
          'en': 'The economic crisis was a catalyst for major political reforms.',
          'tr': 'Ekonomik kriz büyük siyasi reformların katalizörü oldu.'
        },
        {
          'en': 'Her speech became a catalyst for social change in the community.',
          'tr': 'Onun konuşması toplumda sosyal değişimin katalizörü oldu.'
        },
        {
          'en': 'Sometimes a single event can be the catalyst that changes everything.',
          'tr': 'Bazen tek bir olay her şeyi değiştirecek katalizör olabilir.'
        },
        {
          'en': 'Meeting her was the catalyst that started my journey to success.',
          'tr': 'Onunla tanışmak başarıya giden yolcuğumun katalizörü oldu.'
        }
      ],
      'synonyms': ['trigger', 'stimulus', 'spark', 'impetus']
    },
    'dichotomy': {
      'meanings': [
        'İki tamamen zıt şey veya fikir arasındaki bölünme',
        'Muhalif veya uyumsuz iki grup arasında keskin bir ayrım',
        'İkili karşıtlık'
      ],
      'pronunciation': '/daɪˈkɑːtəmi/',
      'wordType': 'Noun (İsim)',
      'sentences': [
        {
          'en': 'There\'s a stark dichotomy between what the company says and what it does.',
          'tr': 'Şirketin söyledikleri ile yaptıklarının arasında keskin bir zıtlık vardır.'
        },
        {
          'en': 'The dichotomy between theory and practice is often significant.',
          'tr': 'Teori ve pratik arasındaki dichotomy sık sık önemlidir.'
        },
        {
          'en': 'The artist explored the dichotomy between nature and technology.',
          'tr': 'Sanatçı doğa ve teknoloji arasındaki zıtlığı keşfetti.'
        },
        {
          'en': 'The false dichotomy presented by the media oversimplified the complex issue.',
          'tr': 'Medya tarafından sunulan sahte ikililik karmaşık konuyu aşırı basitleştirdi.'
        }
      ],
      'synonyms': ['contrast', 'opposition', 'division', 'separation']
    }
  };
  
  // Rastgele kelimeler al
  List<WordModel> getRandomWords(int count) {
    final keys = wordDatabase.keys.toList();
    final random = Random();
    final selectedKeys = <String>{};
    
    // count kadar kelime seç
    while (selectedKeys.length < count && selectedKeys.length < keys.length) {
      selectedKeys.add(keys[random.nextInt(keys.length)]);
    }
    
    return selectedKeys.map((key) => _createWordModel(key)).toList();
  }
  
  // Tekil kelime al
  WordModel? getWord(String word) {
    final data = wordDatabase[word.toLowerCase()];
    if (data == null) return null;
    return _createWordModel(word.toLowerCase());
  }
  
  WordModel _createWordModel(String word) {
    final data = wordDatabase[word]!;
    final sentencesData = data['sentences'] as List;
    
    final exampleSentences = sentencesData.map((s) {
      return ExampleSentence(
        english: s['en'] as String,
        turkish: s['tr'] as String,
      );
    }).toList();
    
    return WordModel(
      id: '',
      word: word,
      meanings: List<String>.from(data['meanings'] as List),
      exampleSentences: exampleSentences,
      pronunciation: data['pronunciation'] as String,
      wordType: data['wordType'] as String,
      synonyms: List<String>.from(data['synonyms'] as List),
    );
  }
  
  // Tüm kelimeleri al
  List<String> getAllWords() {
    return wordDatabase.keys.toList();
  }
}