import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/collection_model.dart';
import '../services/game_api_service.dart';
import 'achievement_provider.dart';
import 'profile_provider.dart';

class CollectionProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GameApiService _apiService = GameApiService();

  List<GameItem> _items = [];
  List<dynamic> _apiGames = [];
  bool _isLoading = false;

  // Filtreleme Değişkenleri
  String _currentFilter = "Tümü";
  String _searchQuery = ""; // Bu değişken içeride kullanılıyor
  String _selectedGenre = "Tümü";
  String _selectedStatus = "Tümü";
  double _minRating = 0.0;
  String _sortBy = "İsim";

  // --- ISTATISTIK GETTERLARI ---
  int get totalGameCount => _items.length;
  int get favoriteCount => _items.where((i) => i.isFavorite).length;
  int get crestCount => _items.where((i) => i.isCrested).length;

  double get averageRating {
    if (_items.isEmpty) return 0.0;
    double total = _items.fold(0, (sum, item) => sum + item.userRating);
    return total / _items.length;
  }

  // --- GETTERLAR ---
  List<GameItem> get rawItems => _items;
  List<dynamic> get apiGames => _apiGames;
  bool get isLoading => _isLoading;
  String get currentFilter => _currentFilter;
  String get searchQuery => _searchQuery; // EKSİK OLAN GETTER BURAYA EKLENDİ
  double get minRating => _minRating;
  String get selectedGenre => _selectedGenre;
  String get selectedStatus => _selectedStatus;

  // --- VERİ ÇEKME VE TETİKLEME ---
  void fetchItems(AchievementProvider achievementProvider, ProfileProvider profileProvider) {
    final String? uid = _auth.currentUser?.uid;
    if (uid == null) {
      _items = [];
      notifyListeners();
      return;
    }

    _db.collection('games')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      _items = snapshot.docs.map((doc) => GameItem.fromMap(doc.data(), doc.id)).toList();
      achievementProvider.checkAchievements(_items, allCollections.length, profileProvider);
      notifyListeners();
    }, onError: (error) {
      debugPrint("Mahzen yükleme hatası: $error");
    });
  }

  // --- GÜNCELLENMİŞ FİLTRELEME MANTIĞI (ZIRHLI) ---
  List<GameItem> get items {
    Iterable<GameItem> filtered = _items;

    // 1. Sol Menü Filtresi (Favoriler veya Özel Koleksiyonlar)
    if (_currentFilter == "Favoriler") {
      filtered = filtered.where((i) => i.isFavorite);
    } else if (_currentFilter != "Tümü") {
      filtered = filtered.where((i) => i.collections.contains(_currentFilter));
    }

    // 2. Arama Sorgusu (İsim içinde harf duyarsız arama)
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((i) => i.name.toLowerCase().contains(_searchQuery.toLowerCase()));
    }

    // 3. Tür Filtresi
    if (_selectedGenre != "Tümü") {
      filtered = filtered.where((i) => i.genres.contains(_selectedGenre));
    }

    // 4. DURUM FİLTRESİ (HATAYI ÇÖZEN KISIM)
    if (_selectedStatus != "Tümü") {
      filtered = filtered.where((i) {
        // Hem Firebase değerini hem seçilen değeri temizleyip kıyaslıyoruz
        String dbStatus = i.status.trim().toLowerCase();
        String selected = _selectedStatus.trim().toLowerCase();

        // Türkçe karakter ve yazım hatalarını normalize et
        if (selected == "basladim" || selected == "başladım") {
          return dbStatus == "basladim" || dbStatus == "başladım";
        }
        if (selected == "yarida" || selected == "yarıda") {
          return dbStatus == "yarida" || dbStatus == "yarıda";
        }

        return dbStatus == selected;
      });
    }

    // 5. Puan Filtresi
    filtered = filtered.where((i) => i.userRating >= _minRating);

    // 6. Listeye çevir ve Sırala
    List<GameItem> result = filtered.toList();
    if (_sortBy == "İsim") {
      result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }

    return result;
  }

  List<String> get allCollections {
    Set<String> colls = {};
    for (var item in _items) {
      for (var c in item.collections) {
        colls.add(c.toString());
      }
    }
    return colls.toList();
  }

  // --- SETTERLAR ---
  void setGenre(String g) { _selectedGenre = g; notifyListeners(); }
  void setStatus(String s) { _selectedStatus = s; notifyListeners(); }
  void setMinRating(double r) { _minRating = r; notifyListeners(); }
  void setFilter(String f) { _currentFilter = f; notifyListeners(); }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners(); // Arama yapıldığında listeyi anında tetikler
  }

  void resetFilters() {
    _currentFilter = "Tümü"; _searchQuery = ""; _selectedGenre = "Tümü";
    _selectedStatus = "Tümü"; _minRating = 0.0; notifyListeners();
  }

  // --- GELİŞMİŞ RASTGELE OYUN SEÇİMİ (MÜHÜRLÜ) ---
  GameItem? getRandomGame({String? collectionName, bool onlyFavorites = false}) {
    List<GameItem> pool = List.from(_items);

    if (onlyFavorites) {
      pool = pool.where((g) => g.isFavorite).toList();
    } else if (collectionName != null && collectionName != "Tümü") {
      pool = pool.where((g) => g.collections.contains(collectionName)).toList();
    }

    if (pool.isEmpty) return null;
    return pool[Random().nextInt(pool.length)];
  }

  // --- OYUN YÖNETİMİ ---
  Future<void> searchGames(String query) async {
    _isLoading = true; notifyListeners();
    try { _apiGames = await _apiService.searchGames(query); } catch (e) { debugPrint(e.toString()); }
    _isLoading = false; notifyListeners();
  }

  Future<void> addItem({
    required String name, required String platform, required String imageUrl,
    required List<dynamic> genres, required int metacritic, required String developer,
    required String releaseDate, required List<dynamic> screenshots,
  }) async {
    final String? uid = _auth.currentUser?.uid;
    if (uid == null) return;
    bool isExists = _items.any((game) => game.name.toLowerCase() == name.toLowerCase());
    if (isExists) throw Exception("Bu oyun zaten kütüphanenizde mühürlü!");

    await _db.collection('games').add({
      'userId': uid, 'name': name, 'platform': platform, 'imageUrl': imageUrl,
      'genres': genres, 'metacritic': metacritic, 'developer': developer,
      'releaseDate': releaseDate, 'screenshots': screenshots, 'userRating': 0.0,
      'isFavorite': false, 'collections': [], 'status': 'Yok', 'createdAt': FieldValue.serverTimestamp(),
      'isCrested': false, // Başlangıçta nişansız ekle
    });
  }

  Future<void> updateGame(String id, Map<String, dynamic> data) async {
    await _db.collection('games').doc(id).update(data);
  }

  Future<void> deleteMultipleItems(List<String> ids) async {
    final batch = _db.batch();
    for (var id in ids) { batch.delete(_db.collection('games').doc(id)); }
    await batch.commit();
  }

  Future<void> deleteCollectionGlobally(String collectionName) async {
    final batch = _db.batch();
    final relatedGames = _items.where((game) => game.collections.contains(collectionName)).toList();
    for (var game in relatedGames) {
      List<dynamic> updated = List.from(game.collections);
      updated.remove(collectionName);
      batch.update(_db.collection('games').doc(game.id), {'collections': updated});
    }
    try {
      await batch.commit();
      notifyListeners();
    } catch (e) {
      debugPrint("Koleksiyon silme hatası: $e");
    }
  }

  Future<void> bulkCrest(List<String> ids, bool crestStatus) async {
    final batch = _db.batch();
    for (var id in ids) {
      batch.update(_db.collection('games').doc(id), {'isCrested': crestStatus});
    }
    await batch.commit();
  }

  Future<void> assignMultipleToCollection(List<String> ids, String collectionName) async {
    if (collectionName.isEmpty) return;
    final batch = _db.batch();
    try {
      for (var id in ids) {
        final game = _items.firstWhere((g) => g.id == id);
        List<dynamic> updatedCollections = List.from(game.collections);
        if (!updatedCollections.contains(collectionName)) {
          updatedCollections.add(collectionName);
          batch.update(_db.collection('games').doc(id), {'collections': updatedCollections});
        }
      }
      await batch.commit();
      notifyListeners();
    } catch (e) {
      debugPrint("Toplu koleksiyon atama hatası: $e");
      rethrow;
    }
  }
}