import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article.dart';

class ApiService {
  static const String _baseUrl = 'https://api.spaceflightnewsapi.net/v4';

  static String _endpointFor(String type) {
    switch (type) {
      case 'news':
        return 'articles';
      case 'blog':
        return 'blogs';
      case 'report':
        return 'reports';
      default:
        return 'articles';
    }
  }

  static Future<List<Article>> fetchList(String type) async {
    final endpoint = _endpointFor(type);
    final response = await http.get(
      Uri.parse('$_baseUrl/$endpoint/?limit=20'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List results = data['results'];
      return results.map((e) => Article.fromJson(e)).toList();
    } else {
      throw Exception('Gagal memuat data');
    }
  }

  static Future<Article> fetchDetail(String type, int id) async {
    final endpoint = _endpointFor(type);
    final response = await http.get(
      Uri.parse('$_baseUrl/$endpoint/$id/'),
    );

    if (response.statusCode == 200) {
      return Article.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Gagal memuat detail');
    }
  }
}
