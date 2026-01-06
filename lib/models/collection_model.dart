import 'package:cloud_firestore/cloud_firestore.dart';

class GameItem {
  final String id;
  final String name;
  final String platform;
  final String imageUrl;
  final List<dynamic> genres;
  final int metacritic;
  final String? developer;
  final String? releaseDate;
  final List<dynamic> screenshots;
  double userRating;
  String thoughts;
  bool isFavorite;
  bool isCrested; // YENİ: Kuzgun Nişanı (Eski Platin mantığı)
  List<dynamic> collections;
  String status;

  final Timestamp createdAt;

  GameItem({
    required this.id,
    required this.name,
    required this.platform,
    required this.imageUrl,
    this.genres = const [],
    this.metacritic = 0,
    this.developer = "Unknown",
    this.releaseDate = "N/A",
    this.screenshots = const [],
    this.userRating = 0.0,
    this.thoughts = "",
    this.isFavorite = false,
    this.isCrested = false, // Varsayılan olarak nişansız
    this.collections = const [],
    this.status = "Yok",
    required this.createdAt,
  });

  factory GameItem.fromMap(Map<String, dynamic> data, String id) {
    return GameItem(
      id: id,
      name: data['name'] ?? '',
      platform: data['platform'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      genres: data['genres'] ?? [],
      metacritic: data['metacritic'] ?? 0,
      developer: data['developer'] ?? 'Unknown',
      releaseDate: data['releaseDate'] ?? 'N/A',
      screenshots: data['screenshots'] ?? [],
      userRating: (data['userRating'] ?? 0.0).toDouble(),
      thoughts: data['thoughts'] ?? '',
      isFavorite: data['isFavorite'] ?? false,
      isCrested: data['isCrested'] ?? false, // Firebase'den oku
      collections: data['collections'] ?? [],
      status: data['status'] ?? 'Yok',
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'platform': platform,
      'imageUrl': imageUrl,
      'genres': genres,
      'metacritic': metacritic,
      'developer': developer,
      'releaseDate': releaseDate,
      'screenshots': screenshots,
      'userRating': userRating,
      'thoughts': thoughts,
      'isFavorite': isFavorite,
      'isCrested': isCrested, // Firebase'e mühürle
      'collections': collections,
      'status': status,
      'createdAt': createdAt,
    };
  }
}