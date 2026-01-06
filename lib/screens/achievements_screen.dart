import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/achievement_provider.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    // Başarımların üzerinde dolaşan kutsal ışık
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AchievementProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF0F041A),
      appBar: AppBar(
        title: const Text("ŞEREF SALONU",
            style: TextStyle(letterSpacing: 3, fontWeight: FontWeight.w900, fontSize: 16, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Arka plan derinlik gradyanı
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.5,
                colors: [Color(0xFF1E0B36), Color(0xFF0F041A)],
              ),
            ),
          ),
          GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8, // Yazıların sığması için hafifçe uzatıldı
                crossAxisSpacing: 18,
                mainAxisSpacing: 18
            ),
            itemCount: provider.allAchievements.length,
            itemBuilder: (context, index) {
              final ach = provider.allAchievements[index];
              final bool unlocked = provider.isUnlocked(ach['id']);
              final Color rarityColor = _getRarityColor(ach['rarity']);

              return _buildAchievementCard(ach, unlocked, rarityColor);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementCard(Map<String, dynamic> ach, bool unlocked, Color rarityColor) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: unlocked ? rarityColor.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.05),
              width: unlocked ? 2 : 1,
            ),
            boxShadow: [
              if (unlocked)
                BoxShadow(color: rarityColor.withValues(alpha: 0.1), blurRadius: 20, spreadRadius: 2),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                // 1. ZEMİN
                Positioned.fill(
                  child: Container(
                    color: unlocked ? const Color(0xFF1E0B36) : Colors.black.withValues(alpha: 0.3),
                  ),
                ),

                // 2. KAZANILMIŞ BAŞARIM EFEKTLERİ
                if (unlocked) ...[
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(-4.0 + (_shimmerController.value * 8), -1.0),
                          end: Alignment(-3.0 + (_shimmerController.value * 8), 1.0),
                          colors: [
                            Colors.transparent,
                            rarityColor.withValues(alpha: 0.05),
                            rarityColor.withValues(alpha: 0.2),
                            rarityColor.withValues(alpha: 0.05),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.4, 0.5, 0.6, 1.0],
                        ),
                      ),
                    ),
                  ),
                ],

                // 3. KİLİTLİ BAŞARIM "SİS" EFEKTİ
                if (!unlocked)
                  Positioned.fill(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                      child: Container(color: Colors.transparent),
                    ),
                  ),

                // 4. İÇERİK KATMANI (ORTALANMIŞ)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center, // Yatayda tam merkezleme
                    children: [
                      // Madalyon Rozeti
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: unlocked ? rarityColor.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.02),
                            border: Border.all(
                                color: unlocked ? rarityColor.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.05)
                            ),
                          ),
                          child: Icon(
                            unlocked ? ach['icon'] : Icons.lock_outline_rounded,
                            size: 34,
                            color: unlocked ? rarityColor : Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Başlık
                      Text(
                        ach['title'].toString().toUpperCase(),
                        textAlign: TextAlign.center, // Metni kendi içinde ortalar
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: unlocked ? Colors.white : Colors.white24,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                          letterSpacing: 1.2,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Açıklama
                      Text(
                        ach['desc'],
                        textAlign: TextAlign.center, // Metni kendi içinde ortalar
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: unlocked ? Colors.white54 : Colors.white.withValues(alpha: 0.1),
                          fontSize: 9.5,
                          height: 1.3,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getRarityColor(int rarity) {
    switch (rarity) {
      case 0: return const Color(0xFFCD7F32); // Bronz
      case 1: return const Color(0xFFC0C0C0); // Gümüş
      case 2: return const Color(0xFFFFD700); // Altın
      case 3: return const Color(0xFFA110FF); // Kuzgun (Mistik Mor)
      default: return Colors.white;
    }
  }
}