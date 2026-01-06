import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/collection_provider.dart';
import '../services/game_api_service.dart';
import 'dart:async';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  Timer? _debounce;

  void _onSearchChanged(String query, CollectionProvider provider) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (query.isNotEmpty) provider.searchGames(query);
    });
  }

  Future<void> _addGameToVault(BuildContext context, dynamic game, CollectionProvider provider) async {
    try {
      final GameApiService apiService = GameApiService();
      final int gameId = game['id'];

      final details = await apiService.fetchGameDetails(game['slug'] ?? game['name'].toString().toLowerCase().replaceAll(' ', '-'));
      final screenshotList = await apiService.fetchScreenshots(gameId);

      List<String> genres = (game['genres'] as List?)
          ?.map((g) => g['name'].toString())
          .toList() ?? [];

      String developerName = "Bilinmeyen Yapımcı";
      if (details != null && details['developers'] != null && (details['developers'] as List).isNotEmpty) {
        developerName = details['developers'][0]['name'];
      }

      String rawDate = game['released'] ?? "N/A";
      String yearOnly = rawDate != "N/A" ? rawDate.split('-')[0] : "N/A";

      await provider.addItem(
        name: game['name'],
        platform: "PC",
        imageUrl: game['background_image'] ?? "",
        genres: genres,
        metacritic: game['metacritic'] ?? 0,
        developer: developerName,
        releaseDate: yearOnly,
        screenshots: screenshotList,
      );

      if (!context.mounted) return;
      _showSnackBar(context, "${game['name']} Mahzen'e mühürlendi!", Colors.deepPurpleAccent);
    } catch (e) {
      if (!context.mounted) return;
      _showSnackBar(context, e.toString().replaceAll("Exception: ", ""), Colors.redAccent);
    }
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        backgroundColor: color.withValues(alpha: 0.9),
        behavior: SnackBarBehavior.floating,
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CollectionProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF0F041A),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              height: 45,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: TextField(
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: "Mahzen'e yeni mühürler fısılda...",
                  hintStyle: TextStyle(color: Colors.white10, fontSize: 13),
                  border: InputBorder.none,
                  icon: Icon(Icons.search_rounded, color: Colors.deepPurpleAccent, size: 20),
                ),
                onChanged: (value) => _onSearchChanged(value, provider),
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Mistik Arka Plan
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1A0B2E), Color(0xFF0F041A)],
              ),
            ),
          ),
          provider.isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.deepPurpleAccent, strokeWidth: 2))
              : provider.apiGames.isEmpty
              ? _buildInitialState()
              : ListView.builder(
            padding: const EdgeInsets.only(top: 120, bottom: 20),
            physics: const BouncingScrollPhysics(),
            itemCount: provider.apiGames.length,
            itemBuilder: (context, index) {
              final game = provider.apiGames[index];
              return _SearchItemCard(
                  game: game,
                  onAdd: () => _addGameToVault(context, game, provider)
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInitialState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.explore_outlined, size: 80, color: Colors.white.withValues(alpha: 0.02)),
          const SizedBox(height: 20),
          const Text(
            "Keşfedilmemiş diyarlar seni bekliyor...",
            style: TextStyle(color: Colors.white10, fontSize: 12, letterSpacing: 1),
          ),
        ],
      ),
    );
  }
}

class _SearchItemCard extends StatelessWidget {
  final dynamic game;
  final VoidCallback onAdd;
  const _SearchItemCard({required this.game, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      height: 90,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.02),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Row(
              children: [
                // Oyun Görseli (Sönük Hayalet Efekti)
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(game['background_image'] ?? ''),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.black.withValues(alpha: 0.4),
                        BlendMode.darken,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game['name'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        game['released']?.toString().split('-')[0] ?? 'N/A',
                        style: const TextStyle(color: Colors.white24, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                // Ekleme Butonu (Mistik Parlama)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.deepPurpleAccent.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.deepPurpleAccent.withValues(alpha: 0.2)),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: Colors.deepPurpleAccent, size: 18),
                    ),
                    onPressed: () {
                      _showConfirmDialog(context);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E0B36),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Mahzen'e Kabul", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
        content: Text("${game['name']} kütüphanene mühürlensin mi?", style: const TextStyle(color: Colors.white54, fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("VAZGEÇ", style: TextStyle(color: Colors.white24))),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onAdd();
            },
            child: const Text("MÜHÜRLE", style: TextStyle(color: Colors.deepPurpleAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}