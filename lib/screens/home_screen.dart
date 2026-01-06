import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import '../providers/collection_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/achievement_provider.dart';
import '../models/collection_model.dart';
import 'game_detail_screen.dart';
import 'search_screen.dart';
import 'collections_list_screen.dart';
import 'profile_screen.dart';
import 'achievements_screen.dart';

// --- Arka Plan Toz Parçacıkları ---
class _DustParticlesPainter extends CustomPainter {
  final List<Offset> particles;
  final double opacity;
  _DustParticlesPainter(this.particles, this.opacity);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: opacity);
    for (var p in particles) {
      canvas.drawCircle(p, 0.7, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  bool _isSelectionMode = false;
  final List<String> _selectedGameIds = [];

  late AnimationController _particleController;
  late AnimationController _shimmerController;

  late List<Offset> _particles;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    // Arka plan animasyonu
    _particleController = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
    _particles = List.generate(35, (index) => Offset(_random.nextDouble(), _random.nextDouble()));

    // Işık sızıntısı ve yarık animasyonu
    _shimmerController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final achProvider = context.read<AchievementProvider>();
      final profileProvider = context.read<ProfileProvider>();
      final collectionProvider = context.read<CollectionProvider>();

      profileProvider.startUserProfileListener();
      collectionProvider.fetchItems(achProvider, profileProvider);
      achProvider.loadUnlockedAchievements();
    });
  }

  @override
  void dispose() {
    _particleController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _getStatusTheme(String status) {
    // Gelen veriyi temizle: Boşlukları at ve küçük harfe çevirerek hata payını sıfırlıyoruz
    final String s = status.trim().toLowerCase();

    switch (s) {
      case 'aktif':
      case 'seferde':
        return {'color': Colors.greenAccent, 'icon': Icons.bolt_rounded, 'text': 'SEFERDE'};
      case 'basladim': // Firebase'den gelen 'Basladim' değerini yakalar
      case 'başladım':
      case 'kesifte':
        return {'color': Colors.blueAccent, 'icon': Icons.explore_rounded, 'text': 'KESİFTE'};
      case 'yarida': // Duraklatılan/Durdurulan oyunlar için 'Yarida' etiketi
      case 'yarıda':
      case 'askida':
        return {'color': Colors.orangeAccent, 'icon': Icons.pause_circle_filled_rounded, 'text': 'ASKIDA'};
      case 'bitirdim':
      case 'bitti':
        return {'color': Colors.purpleAccent, 'icon': Icons.done_all_rounded, 'text': 'BİTTİ'};
      default:
      // Eğer hiçbir şeye uymazsa buraya düşer (Beyaz/Gri görünüm)
        return {'color': Colors.white24, 'icon': Icons.videogame_asset_rounded, 'text': 'MAHZENDE'};
    }
  }

  // --- SEÇİM MANTIĞI ---
  void _toggleSelection(String gameId) {
    HapticFeedback.mediumImpact();
    setState(() {
      if (_selectedGameIds.contains(gameId)) {
        _selectedGameIds.remove(gameId);
        if (_selectedGameIds.isEmpty) _isSelectionMode = false;
      } else {
        _isSelectionMode = true;
        _selectedGameIds.add(gameId);
      }
    });
  }

  void _clearSelection() {
    HapticFeedback.lightImpact();
    setState(() {
      _isSelectionMode = false;
      _selectedGameIds.clear();
    });
  }

  // --- ANA TASARIM BLOKLARI ---
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CollectionProvider>();
    final profile = context.watch<ProfileProvider>();

    // 🏆 FİLTRE VE ARAMA KONTROLÜ
    // Arama sorgusu veya durum filtresi aktifse true döner[cite: 19, 25, 26, 153].
    bool isFiltering = provider.selectedStatus != "Tümü" || provider.searchQuery.isNotEmpty;

    // Vitrin: Sadece Kuzgun Nişanı (Platin) olan oyunlar[cite: 20, 84, 104].
    final platins = provider.items.where((g) => g.isCrested).toList();

    // Arşiv: Filtre varsa tüm sonuçlar, yoksa sadece nişansız oyunlar listelenir[cite: 21, 37].
    List<GameItem> libraryItems = isFiltering
        ? List<GameItem>.from(provider.items)
        : provider.items.where((g) => !g.isCrested).toList();

    // Akıllı Sıralama: Önce Kalbe Mühürlüler (Favoriler), sonra puan sırası[cite: 21, 112].
    libraryItems.sort((a, b) {
      if (a.isFavorite && !b.isFavorite) return -1;
      if (!a.isFavorite && b.isFavorite) return 1;
      return b.userRating.compareTo(a.userRating);
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0F041A),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: _isSelectionMode
            ? IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          onPressed: _clearSelection,
        )
            : Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: Colors.white),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: _isSelectionMode
            ? Text("${_selectedGameIds.length} Secildi", style: const TextStyle(color: Colors.white, fontSize: 16))
            : Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: TextField(
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: const InputDecoration(
              hintText: "Mahzende ara...",
              border: InputBorder.none,
              prefixIcon: Icon(Icons.search_rounded, color: Colors.deepPurpleAccent, size: 18),
              hintStyle: TextStyle(color: Colors.white24),
            ),
            onChanged: (val) => provider.setSearchQuery(val),
          ),
        ),
        actions: [
          if (_isSelectionMode) ...[
            IconButton(
              icon: const Icon(Icons.auto_awesome_rounded, color: Colors.amberAccent),
              onPressed: () => _confirmBulkCrest(context, provider),
            ),
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent),
              onPressed: () => _confirmBulkDelete(context, provider),
            ),
          ] else
            IconButton(
              icon: const Icon(Icons.tune_rounded, color: Colors.white),
              onPressed: () => _showFilterSheet(context, provider),
            ),
        ],
      ),
      drawer: _buildDrawer(context, profile, provider),
      body: Stack(
        children: [
          // Mistik Arka Plan Katmanı
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1A0B2E), Color(0xFF0F041A)],
              ),
            ),
          ),
          // Toz Parçacıkları Animasyonu
          AnimatedBuilder(
            animation: _particleController,
            builder: (context, child) => CustomPaint(
              size: MediaQuery.sizeOf(context),
              painter: _DustParticlesPainter(
                  _particles.map((p) => Offset(
                      p.dx * MediaQuery.sizeOf(context).width,
                      (p.dy + _particleController.value * 0.05) % 1.0 * MediaQuery.sizeOf(context).height
                  )).toList(),
                  0.1
              ),
            ),
          ),
          // Mahzen İçerik Akışı
          provider.items.isEmpty
              ? _buildEmptyState()
              : ListView(
            padding: const EdgeInsets.only(top: 110, bottom: 90),
            children: [
              // --- VİTRİN BÖLÜMÜ (Arama veya filtre yoksa görünür) ---
              if (!isFiltering && platins.isNotEmpty) ...[
                _buildSectionHeader("KUZGUN NİŞANLILAR", Icons.auto_awesome_rounded, Colors.amber),
                SizedBox(
                  height: 240,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: platins.length,
                    itemBuilder: (c, i) => Container(
                      width: 170,
                      margin: const EdgeInsets.only(right: 15),
                      child: _buildModernGameCard(context, provider, platins[i], _selectedGameIds.contains(platins[i].id)),
                    ),
                  ),
                ),
                _buildMistikSeparator(),
              ],

              // --- KÜTÜPHANE BÖLÜMÜ ---
              _buildSectionHeader(
                  isFiltering ? "ARAMA SONUÇLARI" : "MAHZEN ARŞİVİ",
                  isFiltering ? Icons.search_rounded : Icons.library_books_rounded,
                  Colors.deepPurpleAccent
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                ),
                itemCount: libraryItems.length,
                itemBuilder: (context, index) => _buildModernGameCard(
                    context,
                    provider,
                    libraryItems[index],
                    _selectedGameIds.contains(libraryItems[index].id)
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: _isSelectionMode
          ? FloatingActionButton(
        backgroundColor: Colors.orangeAccent,
        child: const Icon(Icons.check_rounded, color: Colors.black, size: 30),
        onPressed: () => _showBulkCollectionDialog(context, provider),
      )
          : _buildFab(context, provider),
    );
  }

  // --- Mistik Yarık (Ayırıcı) ---
  Widget _buildMistikSeparator() {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          height: 60,
          margin: const EdgeInsets.symmetric(vertical: 10),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 1,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, Colors.deepPurpleAccent.withValues(alpha: 0.2), Colors.transparent],
                  ),
                ),
              ),
              Container(
                height: 2,
                width: 200,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(-2.0 + (_shimmerController.value * 4), 0),
                    end: Alignment(-1.0 + (_shimmerController.value * 4), 0),
                    colors: [
                      Colors.transparent,
                      Colors.purpleAccent.withValues(alpha: 0.6),
                      Colors.deepPurpleAccent,
                      Colors.purpleAccent.withValues(alpha: 0.6),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Bölüm Başlıkları ---
  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 15),
      child: Row(
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 10),
          Text(
              title,
              style: TextStyle(
                  color: color.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  fontSize: 10
              )
          ),
        ],
      ),
    );
  }

  // --- PROFİL PANELİ (Drawer) ---
  Widget _buildDrawer(BuildContext context, ProfileProvider profile, CollectionProvider provider) {
    return Drawer(
      backgroundColor: const Color(0xFF0F041A),
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E0B36), Color(0xFF0F041A)],
              ),
              border: Border(bottom: BorderSide(color: Colors.deepPurpleAccent, width: 0.5)),
            ),
            currentAccountPicture: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.deepPurpleAccent, width: 2),
                boxShadow: [BoxShadow(color: Colors.deepPurpleAccent.withValues(alpha: 0.3), blurRadius: 10)],
              ),
              child: CircleAvatar(
                backgroundColor: const Color(0xFF1A0B2E),
                backgroundImage: profile.userPhoto.isNotEmpty
                    ? (profile.userPhoto.startsWith('http') ? NetworkImage(profile.userPhoto) : FileImage(File(profile.userPhoto)) as ImageProvider)
                    : null,
                child: profile.userPhoto.isEmpty ? const Icon(Icons.person, color: Colors.white24, size: 40) : null,
              ),
            ),
            accountName: Text(
                profile.userName.toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2, fontSize: 16)
            ),
            accountEmail: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.deepPurpleAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.deepPurpleAccent.withValues(alpha: 0.3)),
              ),
              child: Text(
                  profile.userRank,
                  style: const TextStyle(color: Colors.deepPurpleAccent, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1.5)
              ),
            ),
          ),

          // Sadeleştirilmiş Rün Kesiği
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: Row(
              children: [
                Expanded(child: Container(height: 1, decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.transparent, Colors.white10])))),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Icon(Icons.auto_awesome_rounded, color: Colors.white10, size: 14)),
                Expanded(child: Container(height: 1, decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.white10, Colors.transparent])))),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              children: [
                _buildDrawerButton(
                  icon: Icons.grid_view_rounded,
                  label: "TÜM MAHZEN",
                  color: Colors.white70,
                  onTap: () { provider.setFilter("Tümü"); Navigator.pop(context); },
                ),
                _buildDrawerButton(
                  icon: Icons.favorite_rounded,
                  label: "KALBE MÜHÜRLÜLER",
                  color: Colors.redAccent,
                  onTap: () { provider.setFilter("Favoriler"); Navigator.pop(context); },
                ),
                _buildDrawerButton(
                  icon: Icons.emoji_events_rounded,
                  label: "ŞEREF SALONU",
                  color: Colors.amber,
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (c) => const AchievementsScreen()));
                  },
                ),
                _buildDrawerButton(
                  icon: Icons.auto_awesome_motion_rounded,
                  label: "ODA AYARLARI",
                  color: Colors.blueAccent,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (c) => const CollectionsListScreen()));
                  },
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white10),
          _buildDrawerButton(
            icon: Icons.settings_rounded,
            label: "MUHAFIZ AYARLARI",
            color: Colors.white24,
            isSmall: true,
            onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (c) => const ProfileScreen())); },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Drawer Buton Yapıcı
  Widget _buildDrawerButton({required IconData icon, required String label, required Color color, required VoidCallback onTap, bool isSmall = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: isSmall ? 10 : 14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: isSmall ? 18 : 22),
              const SizedBox(width: 15),
              Text(
                label,
                style: TextStyle(color: color.withValues(alpha: 0.8), fontWeight: FontWeight.w900, fontSize: isSmall ? 11 : 13, letterSpacing: 1.5),
              ),
              const Spacer(),
              Icon(Icons.chevron_right_rounded, color: Colors.white.withValues(alpha: 0.1), size: 16),
            ],
          ),
        ),
      ),
    );
  }

  // --- OYUN KARTI (Modern Kapak - Güncellenmiş) ---
  Widget _buildModernGameCard(BuildContext context, CollectionProvider provider, GameItem game, bool isSelected) {
    // 🏆 DURUM TEMASI: Veritabanı değerleriyle (Basladim, Yarida) tam eşleşme sağlar
    final theme = _getStatusTheme(game.status);
    final bool isNisanli = game.isCrested;

    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return GestureDetector(
          // Seçim modu açıksa seçer, kapalıysa detaya gider
          onTap: () => _isSelectionMode
              ? _toggleSelection(game.id)
              : Navigator.push(context, MaterialPageRoute(builder: (c) => GameDetailScreen(game: game))),
          onLongPress: () => _toggleSelection(game.id),
          child: AnimatedScale(
            scale: isSelected ? 0.95 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isSelected
                      ? Colors.deepPurpleAccent
                      : (isNisanli ? const Color(0xFFFFB300).withValues(alpha: 0.8) : Colors.white10),
                  width: (isNisanli || isSelected) ? 2.5 : 1,
                ),
                boxShadow: [
                  if (isNisanli)
                    BoxShadow(color: const Color(0xFFFFB300).withValues(alpha: 0.3), blurRadius: 20, spreadRadius: 2),
                  if (isSelected)
                    BoxShadow(color: Colors.deepPurpleAccent.withValues(alpha: 0.4), blurRadius: 15),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    // Arka Plan Görseli
                    Positioned.fill(
                      child: Image.network(
                        game.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(color: Colors.black, child: const Icon(Icons.videogame_asset, color: Colors.white10)),
                      ),
                    ),

                    // Kuzgun Nişanı Parlaması
                    if (isNisanli)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment(-4.0 + (_shimmerController.value * 8), -0.5),
                              end: Alignment(-3.0 + (_shimmerController.value * 8), 0.5),
                              colors: [
                                Colors.transparent,
                                const Color(0xFFFFD700).withValues(alpha: 0.0),
                                const Color(0xFFFFD700).withValues(alpha: 0.45),
                                const Color(0xFFFFD700).withValues(alpha: 0.0),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
                            ),
                          ),
                        ),
                      ),

                    // Karartma Gradyanı
                    Positioned.fill(
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0.4, 1.0],
                            colors: [Colors.transparent, Colors.black],
                          ),
                        ),
                      ),
                    ),

                    // 🏷️ DURUM ETİKETİ (SEFERDE, KESİFTE, ASKIDA vb.)
                    Positioned(
                      top: 10, left: 10,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            color: Colors.black.withValues(alpha: 0.5),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(theme['icon'], size: 11, color: theme['color']),
                                const SizedBox(width: 5),
                                Text(
                                    theme['text'],
                                    style: TextStyle(color: theme['color'], fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5)
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Oyun Adı ve Puan Paneli
                    Positioned(
                      bottom: 12, left: 12, right: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            game.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.3),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              if (game.isFavorite)
                                const Padding(
                                  padding: EdgeInsets.only(right: 8),
                                  child: Icon(Icons.favorite_rounded, color: Colors.redAccent, size: 14),
                                ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.star_rounded, color: Colors.amber, size: 12),
                                    const SizedBox(width: 2),
                                    Text(game.userRating.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Seçim Katmanı
                    if (isSelected)
                      Positioned.fill(
                        child: Container(
                          color: Colors.deepPurpleAccent.withValues(alpha: 0.35),
                          child: const Center(
                            child: CircleAvatar(
                              backgroundColor: Colors.white,
                              child: Icon(Icons.check_rounded, color: Colors.deepPurpleAccent),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // --- DİALOG VE MODALLAR ---
  void _confirmBulkCrest(BuildContext context, CollectionProvider provider) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF1E0B36),
        title: const Text("Kuzgun Nisani", style: TextStyle(color: Colors.white)),
        content: const Text("Secili oyunlara Kuzgun Nisani muhurlensin mi?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("VAZGEÇ", style: TextStyle(color: Colors.white38))),
          TextButton(onPressed: () async { await provider.bulkCrest(_selectedGameIds, false); _clearSelection(); Navigator.pop(c); }, child: const Text("KALDIR", style: TextStyle(color: Colors.white38))),
          TextButton(onPressed: () async { await provider.bulkCrest(_selectedGameIds, true); _clearSelection(); Navigator.pop(c); }, child: const Text("MUHURLE", style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  void _confirmBulkDelete(BuildContext context, CollectionProvider provider) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF1E0B36),
        title: const Text("Sil", style: TextStyle(color: Colors.white)),
        content: const Text("Secili oyunlar silinecek. Emin misin?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("VAZGEÇ")),
          TextButton(onPressed: () async { await provider.deleteMultipleItems(_selectedGameIds); _clearSelection(); Navigator.pop(c); }, child: const Text("SIL", style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
  }

  void _showBulkCollectionDialog(BuildContext context, CollectionProvider provider) {
    final TextEditingController newCollController = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF1E0B36),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Odaya Muhurle", style: TextStyle(color: Colors.white)),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: newCollController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "Yeni Oda Ismi Yaz...",
                  hintStyle: TextStyle(color: Colors.white24),
                ),
              ),
              if (provider.allCollections.isNotEmpty) ...[
                const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(color: Colors.white10)),
                ...provider.allCollections.map((coll) => ListTile(
                  leading: const Icon(Icons.auto_awesome_motion_rounded, color: Colors.deepPurpleAccent, size: 20),
                  title: Text(coll, style: const TextStyle(color: Colors.white)),
                  onTap: () async {
                    await provider.assignMultipleToCollection(_selectedGameIds, coll);
                    _clearSelection();
                    Navigator.pop(c);
                  },
                )),
              ]
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("VAZGEÇ", style: TextStyle(color: Colors.white38))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurpleAccent),
            onPressed: () async {
              if (newCollController.text.isNotEmpty) {
                await provider.assignMultipleToCollection(_selectedGameIds, newCollController.text);
                _clearSelection();
                Navigator.pop(c);
              }
            },
            child: const Text("MUHURLE"),
          ),
        ],
      ),
    );
  }

  // Speed Dial
  Widget _buildFab(BuildContext context, CollectionProvider provider) {
    return SpeedDial(
      icon: Icons.add_rounded, activeIcon: Icons.close_rounded,
      backgroundColor: Colors.deepPurpleAccent,
      overlayColor: Colors.black, overlayOpacity: 0.8,
      children: [
        SpeedDialChild(
            child: const Icon(Icons.search, color: Colors.white),
            backgroundColor: Colors.blueAccent,
            label: 'Yeni Oyun',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const SearchScreen()))
        ),
        SpeedDialChild(
            child: const Icon(Icons.casino, color: Colors.white),
            backgroundColor: Colors.teal,
            label: 'Ne Oynasam?',
            onTap: () => _showDecisionMenu(context, provider)
        ),
        SpeedDialChild(
            child: const Icon(Icons.auto_awesome_motion, color: Colors.white),
            backgroundColor: Colors.orange,
            label: 'Odalar',
            onTap: () {
              if (provider.allCollections.isEmpty) {
                HapticFeedback.heavyImpact();
                setState(() => _isSelectionMode = true);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Oda inşa etmek için önce oyunlarını seç, sonra sağ alttaki mühürle butonuna bas!"),
                      backgroundColor: Colors.deepPurpleAccent,
                    )
                );
              } else {
                Navigator.push(context, MaterialPageRoute(builder: (c) => const CollectionsListScreen()));
              }
            }
        ),
      ],
    );
  }

  // Kader Çarkı
  void _showDecisionMenu(BuildContext context, CollectionProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E0B36),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (c) => Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("KADER ÇARKI", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 16)),
            const SizedBox(height: 20),
            _buildDecisionOption(
              icon: Icons.all_inclusive_rounded,
              color: Colors.blueAccent,
              title: "Tum Mahzenden Sec",
              subtitle: "Kutuphanendeki herhangi bir macera",
              onTap: () {
                final game = provider.getRandomGame();
                _handleDecisionResult(context, game);
              },
            ),
            _buildDecisionOption(
              icon: Icons.favorite_rounded,
              color: Colors.redAccent,
              title: "Favorilerden Sec",
              subtitle: "Sadece kalbine muhurledigin oyunlar",
              onTap: () {
                final game = provider.getRandomGame(onlyFavorites: true);
                _handleDecisionResult(context, game);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDecisionOption({required IconData icon, required Color color, required String title, required String subtitle, required VoidCallback onTap}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
      leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color)),
      title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 11)),
      onTap: onTap,
    );
  }

  void _handleDecisionResult(BuildContext context, GameItem? game) {
    Navigator.pop(context);
    if (game != null) {
      HapticFeedback.heavyImpact();
      Navigator.push(context, MaterialPageRoute(builder: (c) => GameDetailScreen(game: game)));
    }
  }

  void _showFilterSheet(BuildContext context, CollectionProvider provider) {
    showModalBottomSheet(
        context: context,
        backgroundColor: const Color(0xFF1E0B36),
        builder: (c) => Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Filtrele", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  DropdownButton<String>(
                      isExpanded: true,
                      dropdownColor: const Color(0xFF1E0B36),
                      style: const TextStyle(color: Colors.white),
                      value: provider.selectedStatus,
                      // BURAYI GÜNCELLE: Case sensitive (Büyük/Küçük harf) Firebase ile aynı olmalı
                      items: ["Tümü", "Aktif", "Basladim", "Bitirdim", "Yarida"]
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) {
                        provider.setStatus(v!);
                        Navigator.pop(c);
                      }
                  )
                ]
            )
        )
    );
  }

  Widget _buildEmptyState() {
    return const Center(child: Text("Mahzen bos. Yeni bir mühür ekle!", style: TextStyle(color: Colors.white24)));
  }
}