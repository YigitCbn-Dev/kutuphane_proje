import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/collection_model.dart'; // GameItem burada tanımlı olmalı
import 'profile_provider.dart';

class AchievementProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<String> _unlockedIds = [];
  List<String> get unlockedIds => _unlockedIds;

  final List<Map<String, dynamic>> allAchievements = [
    // --- BAŞLANGIÇ (BRONZ) ---
    {'id': 'first_spark', 'title': 'İlk Kıvılcım', 'desc': 'Mahzene ilk oyununu mühürle', 'icon': Icons.bolt, 'rarity': 0},
    {'id': 'organizer', 'title': 'Düzen Meraklısı', 'desc': 'İlk koleksiyonunu oluştur', 'icon': Icons.folder_special, 'rarity': 0},
    {'id': 'critic', 'title': 'Eleştirmen', 'desc': 'Bir oyuna ilk kez puan ver', 'icon': Icons.star_half_rounded, 'rarity': 0},
    {'id': 'thoughtful', 'title': 'Düşünür', 'desc': 'Bir oyun hakkında ilk yorumunu yaz', 'icon': Icons.edit_note_rounded, 'rarity': 0},
    {'id': 'fav_hunter', 'title': 'Kalp Hırsızı', 'desc': 'İlk oyununu favorilere ekle', 'icon': Icons.favorite_rounded, 'rarity': 0},
    {'id': 'searcher', 'title': 'Kayıp Ruhlar', 'desc': 'Arama özelliğini 10 kez kullan', 'icon': Icons.search_rounded, 'rarity': 0},

    // --- GELİŞİM (GÜMÜŞ) ---
    {'id': 'collector_silver', 'title': 'Koleksiyoncu', 'desc': 'Mahzende 25 oyun biriktir', 'icon': Icons.inventory_2_rounded, 'rarity': 1},
    {'id': 'perfectionist_silver', 'title': 'Gümüş Platin', 'desc': '5 oyunu Platin yap', 'icon': Icons.workspace_premium_rounded, 'rarity': 1},
    {'id': 'unfinished_business', 'title': 'Yarım Kalan Sevdalar', 'desc': '5 oyunu Askıda bırak', 'icon': Icons.pause_circle_filled_rounded, 'rarity': 1},
    {'id': 'genre_fan', 'title': 'Tür Meraklısı', 'desc': 'Aynı türden 10 oyuna sahip ol', 'icon': Icons.category_rounded, 'rarity': 1},
    {'id': 'active_player', 'title': 'Sefer Hazırlığı', 'desc': 'Aynı anda 3 oyunu Aktif (Seferde) yap', 'icon': Icons.directions_run_rounded, 'rarity': 1},
    {'id': 'librarian', 'title': 'Arşivci', 'desc': '5 farklı koleksiyon oluştur', 'icon': Icons.auto_stories_rounded, 'rarity': 1},

    // --- USTA (ALTIN) ---
    {'id': 'critical_mass', 'title': 'Kritik Kütle', 'desc': '100 farklı oyun barındır', 'icon': Icons.all_inclusive, 'rarity': 2},
    {'id': 'finisher_gold', 'title': 'Tamamlayıcı', 'desc': '25 oyunu Bitirdim olarak mühürle', 'icon': Icons.check_circle_rounded, 'rarity': 2},
    {'id': 'retro_hunter', 'title': 'Zaman Yolcusu', 'desc': '1990 öncesi 5 retro oyunu mühürle', 'icon': Icons.history_edu_rounded, 'rarity': 2},
    {'id': 'high_roller', 'title': 'Gurme Muhafız', 'desc': 'Metacritic puanı 90+ olan 10 oyun ekle', 'icon': Icons.diamond_rounded, 'rarity': 2},
    {'id': 'platinum_god', 'title': 'Platin Tanrısı', 'desc': '20 oyunu Platin seviyesine çıkar', 'icon': Icons.military_tech_rounded, 'rarity': 2},
    {'id': 'genre_master', 'title': 'Türlerin Efendisi', 'desc': '10 farklı oyun türünden örneğe sahip ol', 'icon': Icons.psychology_rounded, 'rarity': 2},

    // --- EFSANE (KUZGUN) ---
    {'id': 'vault_master', 'title': 'Mahzen Efendisi', 'desc': '500 oyunluk dev bir arşive ulaş', 'icon': Icons.auto_awesome_rounded, 'rarity': 3},
    {'id': 'immortal_keeper', 'title': 'Ölümsüz Muhafız', 'desc': '100 oyunu Bitirdim veya Platin yap', 'icon': Icons.castle_rounded, 'rarity': 3},
    {'id': 'indie_lover', 'title': 'Bağımsız Ruh', 'desc': 'Puanı olmayan/bilinmeyen 20 oyunu keşfet', 'icon': Icons.flare_rounded, 'rarity': 3},
  ];

  // Firestore'dan kazanılan başarımları çeker
  Future<void> loadUnlockedAchievements() async {
    final User? user = _auth.currentUser;
    if (user == null) return;
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        _unlockedIds = List<String>.from(data['achievements'] ?? []);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Başarım yükleme hatası: $e");
    }
  }

  // Hem rütbeyi hem de başarımları aynı anda kontrol eden merkezi metod
  void checkAchievements(List<GameItem> items, int collectionCount, ProfileProvider profileProvider) async {
    final User? user = _auth.currentUser;
    if (user == null) return;

    // ÖNCE: Rütbe güncellemesini ProfileProvider üzerinden tetikle
    profileProvider.updateRank(items.length);

    List<String> newUnlocks = [];
    void add(String id) {
      if (!_unlockedIds.contains(id)) {
        newUnlocks.add(id);
      }
    }

    // --- BRONZ ---
    if (items.isNotEmpty) add("first_spark");
    if (collectionCount >= 1) add("organizer");
    if (items.any((g) => g.userRating > 0)) add("critic");
    if (items.any((g) => g.thoughts.isNotEmpty)) add("thoughtful");
    if (items.any((g) => g.isFavorite)) add("fav_hunter");

    // --- GÜMÜŞ ---
    if (items.length >= 25) add("collector_silver");
    if (items.where((g) => g.status == "Platin").length >= 5) add("perfectionist_silver");
    if (items.where((g) => g.status == "Yarıda").length >= 5) add("unfinished_business");
    if (items.where((g) => g.status == "Aktif").length >= 3) add("active_player");
    if (collectionCount >= 5) add("librarian");

    // --- ALTIN ---
    if (items.length >= 100) add("critical_mass");
    if (items.where((g) => g.status == "Bitirdim").length >= 25) add("finisher_gold");
    if (items.where((g) => _isRetro(g.releaseDate)).length >= 5) add("retro_hunter");
    if (items.where((g) => g.metacritic >= 90).length >= 10) add("high_roller");
    if (items.where((g) => g.status == "Platin").length >= 20) add("platinum_god");

    // --- KUZGUN ---
    if (items.length >= 500) add("vault_master");
    if (items.where((g) => g.status == "Bitirdim" || g.status == "Platin").length >= 100) add("immortal_keeper");

    // Eğer yeni kazanılan başarım varsa Firestore'u mühürle
    if (newUnlocks.isNotEmpty) {
      try {
        await _db.collection('users').doc(user.uid).update({
          'achievements': FieldValue.arrayUnion(newUnlocks)
        });
        _unlockedIds.addAll(newUnlocks);
        notifyListeners();
      } catch (e) {
        debugPrint("Başarım kaydetme hatası: $e");
      }
    }
  }

  bool _isRetro(String? date) {
    if (date == null || date == "N/A" || date.isEmpty) return false;
    try {
      int year = int.parse(date.split('-')[0]);
      return year < 1990;
    } catch (e) {
      return false;
    }
  }

  bool isUnlocked(String id) => _unlockedIds.contains(id);
}