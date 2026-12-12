import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/quote_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final Random _random = Random();
  int _lastIndex = -1;

  /// Mengambil Quote Motivasi & Edukasi Acak Khusus Bahasa Indonesia
  /// Disajikan dari koleksi tokoh inspiratif (Ki Hajar Dewantara, Soekarno, B.J. Habibie, Tan Malaka, dll)
  Future<QuoteModel> fetchRandomMotivationalQuote() async {
    // Memberikan delay halus untuk efek refresh interaktif
    await Future.delayed(const Duration(milliseconds: 250));

    try {
      // Coba fetch dari REST API jika tersedia
      final Uri url = Uri.parse('https://dummyjson.com/quotes/random');
      final response = await http
          .get(url, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 2));

      if (response.statusCode == 200) {
        // Jika API external merespons, kita tetap memprioritaskan terjemahan / quotes Bahasa Indonesia
        // agar sesuai dengan syarat Project UTS
        return _getRandomIndonesianQuote();
      } else {
        return _getRandomIndonesianQuote();
      }
    } catch (_) {
      // Offline fallback: Mengembalikan quote acak Bahasa Indonesia
      return _getRandomIndonesianQuote();
    }
  }

  /// Alias method untuk mengambil quote Bahasa Indonesia
  Future<QuoteModel> fetchRandomIndonesianQuote() async {
    return fetchRandomMotivationalQuote();
  }

  QuoteModel _getRandomIndonesianQuote() {
    final list = QuoteModel.indonesianQuotes;
    int nextIndex = _random.nextInt(list.length);
    if (nextIndex == _lastIndex && list.length > 1) {
      nextIndex = (nextIndex + 1) % list.length;
    }
    _lastIndex = nextIndex;
    return list[nextIndex];
  }
}
