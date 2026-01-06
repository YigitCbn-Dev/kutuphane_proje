import 'dart:convert';
import 'package:http/http.dart' as http;

class GameApiService {
  static const String _baseUrl = 'https://api.rawg.io/api';
  static const String _apiKey = 'deb4e2ae111c4d0799b30330384c06e1';

  Future<List<dynamic>> fetchGames() async {
    final url = Uri.parse('$_baseUrl/games?key=$_apiKey&page_size=20');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['results'];
    } else {
      throw Exception('Oyunlar yüklenemedi');
    }
  }

  Future<List<dynamic>> searchGames(String query) async {
    final url = Uri.parse('$_baseUrl/games?key=$_apiKey&search=$query&page_size=20');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['results'];
    } else {
      throw Exception('Arama başarısız');
    }
  }

  Future<Map<String, dynamic>> fetchGameDetails(String gameName) async {
    final slug = gameName.toLowerCase().replaceAll(' ', '-').replaceAll(':', '').replaceAll('\'', '');
    final url = Uri.parse('$_baseUrl/games/$slug?key=$_apiKey');

    final response = await http.get(url);
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      return {};
    }
  }

  // GÖRSEL ÇEKME: Artık isim yerine ID (game_pk) kullanıyoruz.
  Future<List<String>> fetchScreenshots(int gameId) async {
    final url = Uri.parse('$_baseUrl/games/$gameId/screenshots?key=$_apiKey');

    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List results = data['results'];
      return results.map((item) => item['image'] as String).toList();
    } else {
      return [];
    }
  }
}