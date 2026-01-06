import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/collection_provider.dart';

class CollectionsListScreen extends StatefulWidget {
  const CollectionsListScreen({super.key});

  @override
  State<CollectionsListScreen> createState() => _CollectionsListScreenState();
}

class _CollectionsListScreenState extends State<CollectionsListScreen> {
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CollectionProvider>();

    final collections = provider.allCollections
        .where((c) => c.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0F041A),
      extendBodyBehindAppBar: true, // İçeriğin AppBar arkasına sızması için
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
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
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: TextField(
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: "Odalarda ara...",
                  hintStyle: TextStyle(color: Colors.white24, fontSize: 13),
                  border: InputBorder.none,
                  icon: Icon(Icons.search_rounded, color: Colors.deepPurpleAccent, size: 20),
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Arka plan derinliği
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1A0B2E), Color(0xFF0F041A)],
              ),
            ),
          ),
          collections.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
            padding: const EdgeInsets.only(left: 20, right: 20, top: 120, bottom: 30),
            itemCount: collections.length,
            itemBuilder: (context, index) {
              final name = collections[index];
              final gamesInColl = provider.rawItems
                  .where((game) => game.collections.contains(name))
                  .toList();

              return _buildCollectionOdaCard(context, provider, name, gamesInColl);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionOdaCard(BuildContext context, CollectionProvider provider, String name, List games) {
    // Koleksiyondaki ilk oyunun görselini arka plan yapmak için alıyoruz
    String? bgImage = games.isNotEmpty ? games.first.imageUrl : null;

    return GestureDetector(
      onTap: () {
        provider.resetFilters();
        provider.setFilter(name);
        Navigator.pop(context);
      },
      onLongPress: () => _confirmDelete(context, provider, name),
      child: Container(
        height: 110,
        margin: const EdgeInsets.only(bottom: 16),
        child: Stack(
          children: [
            // 1. ODA GÖRSEL YANSIMASI (Blur efekti ile)
            if (bgImage != null)
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.network(
                    bgImage,
                    fit: BoxFit.cover,
                    color: Colors.black.withValues(alpha: 0.6),
                    colorBlendMode: BlendMode.darken,
                  ),
                ),
              ),

            // 2. GLASSMORPHISM KATMANI
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                  ),
                ),
              ),
            ),

            // 3. İÇERİK
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.deepPurpleAccent, Colors.deepPurple.shade900],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.deepPurpleAccent.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: const Icon(Icons.door_sliding_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            "${games.length} MÜHÜR",
                            style: const TextStyle(
                              color: Colors.deepPurpleAccent,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white24, size: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_stories_rounded, size: 60, color: Colors.white.withValues(alpha: 0.03)),
          const SizedBox(height: 20),
          const Text(
            "Yazılmamış bir tarihçe...",
            style: TextStyle(color: Colors.white12, fontSize: 14, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, CollectionProvider provider, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E0B36),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "$name Odasını Yık?",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1),
        ),
        content: const Text(
          "Odayı silmek mühürleri bozmaz, sadece oyunlar ana mahzene döner.",
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("VAZGEÇ", style: TextStyle(color: Colors.white24)),
          ),
          TextButton(
            onPressed: () async {
              await provider.deleteCollectionGlobally(name);
              if (mounted) Navigator.pop(context);
            },
            child: const Text("ODAYI YIK", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}