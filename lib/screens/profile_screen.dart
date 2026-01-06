import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/profile_provider.dart';
import '../providers/collection_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late TextEditingController _nameController;
  String? _tempImagePath;
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>();
    _nameController = TextEditingController(text: profile.userName);
    _tempImagePath = profile.userPhoto;

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 2.0, end: 15.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _getRankTheme(String currentRank) {
    switch (currentRank) {
      case 'Mahzen Lordu': return {'icon': Icons.workspace_premium_rounded, 'color': Colors.amber, 'aura': Colors.amberAccent};
      case 'Efsanevi Muhafız': return {'icon': Icons.auto_awesome_rounded, 'color': Colors.deepPurpleAccent, 'aura': Colors.purpleAccent};
      case 'Kuzgun Efendisi': return {'icon': Icons.history_edu_rounded, 'color': Colors.blueAccent, 'aura': Colors.cyanAccent};
      case 'Kıdemli Arşivci': return {'icon': Icons.shield_rounded, 'color': Colors.greenAccent, 'aura': Colors.lightGreenAccent};
      case 'Mahzen Kalfası': return {'icon': Icons.fort_rounded, 'color': Colors.orangeAccent, 'aura': Colors.orange};
      default: return {'icon': Icons.person_outline_rounded, 'color': Colors.white38, 'aura': Colors.white10};
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();
    final collectionProvider = context.watch<CollectionProvider>();
    final rankTheme = _getRankTheme(profileProvider.userRank);

    return Scaffold(
      backgroundColor: const Color(0xFF0F041A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("MUHAFIZ KAYDI",
            style: TextStyle(letterSpacing: 3, fontWeight: FontWeight.w900, fontSize: 16, color: Colors.white)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          children: [
            // MUHAFIZ MÜHÜRÜ (Profil Fotoğrafı)
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  AnimatedBuilder(
                    animation: _glowAnimation,
                    builder: (context, child) {
                      return Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: rankTheme['color'].withValues(alpha: 0.5), width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: rankTheme['color'].withValues(alpha: 0.2),
                              blurRadius: _glowAnimation.value,
                              spreadRadius: _glowAnimation.value / 3,
                            )
                          ],
                        ),
                        child: child,
                      );
                    },
                    child: GestureDetector(
                      onTap: () async {
                        HapticFeedback.lightImpact();
                        final XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery);
                        if (image != null && mounted) {
                          setState(() => _tempImagePath = image.path);
                        }
                      },
                      child: CircleAvatar(
                        radius: 65,
                        backgroundColor: const Color(0xFF1E0B36),
                        backgroundImage: _tempImagePath != null && _tempImagePath!.isNotEmpty
                            ? (_tempImagePath!.startsWith('http')
                            ? NetworkImage(_tempImagePath!) as ImageProvider
                            : FileImage(File(_tempImagePath!)))
                            : null,
                        child: _tempImagePath == null || _tempImagePath!.isEmpty
                            ? const Icon(Icons.person_rounded, size: 55, color: Colors.white10)
                            : null,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: rankTheme['color'],
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF0F041A), width: 3),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 10)],
                    ),
                    child: Icon(rankTheme['icon'], size: 20, color: const Color(0xFF0F041A)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // RÜTBE ETİKETİ
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: rankTheme['color'].withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: rankTheme['color'].withValues(alpha: 0.2)),
              ),
              child: Text(
                profileProvider.userRank.toUpperCase(),
                style: TextStyle(
                  color: rankTheme['color'],
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: 40),

            _buildSectionHeader("KİMLİK BİLGİSİ"),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: TextField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.shield_rounded, color: Colors.deepPurpleAccent, size: 20),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.05),
                    hintText: "Muhafız ismi...",
                    hintStyle: const TextStyle(color: Colors.white10),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(18),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),

            _buildSectionHeader("MAHZEN İSTATİSTİKLERİ"),
            const SizedBox(height: 15),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 15,
              crossAxisSpacing: 15,
              childAspectRatio: 1.5,
              children: [
                _buildStatMadalyon("Toplam Oyun", collectionProvider.totalGameCount.toString(), Icons.videogame_asset_rounded, Colors.blueAccent),
                _buildStatMadalyon("Favoriler", collectionProvider.favoriteCount.toString(), Icons.favorite_rounded, Colors.redAccent),
                _buildStatMadalyon("Kuzgun Nişanı", collectionProvider.crestCount.toString(), Icons.auto_awesome_rounded, Colors.amber),
                _buildStatMadalyon("Ort. Puan", collectionProvider.averageRating.toStringAsFixed(1), Icons.star_rounded, Colors.tealAccent),
              ],
            ),
            const SizedBox(height: 40),

            _buildSectionHeader("AKTİF ODALAR (KOLEKSİYONLAR)"),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.02),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: collectionProvider.allCollections.isEmpty
                  ? const Padding(
                padding: EdgeInsets.all(30),
                child: Center(child: Text("Henüz bir oda mühürlenmedi...", style: TextStyle(color: Colors.white10, fontSize: 12))),
              )
                  : ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                itemCount: collectionProvider.allCollections.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final name = collectionProvider.allCollections[index];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: ListTile(
                      tileColor: Colors.white.withValues(alpha: 0.03),
                      dense: true,
                      leading: const Icon(Icons.door_sliding_rounded, color: Colors.deepPurpleAccent, size: 20),
                      title: Text(name, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
                      trailing: const Icon(Icons.delete_outline_rounded, color: Colors.white10, size: 18),
                      onLongPress: () {
                        HapticFeedback.vibrate();
                        _confirmCollDelete(context, collectionProvider, name);
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 50),

            // MÜHÜRLEME BUTONU
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurpleAccent,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 12,
                shadowColor: Colors.deepPurpleAccent.withValues(alpha: 0.5),
              ),
              onPressed: () async {
                HapticFeedback.heavyImpact();
                await profileProvider.updateProfile(_nameController.text, _tempImagePath ?? "");
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text("Profil kayıtları Mahzen'e mühürlendi!", style: TextStyle(fontWeight: FontWeight.bold)),
                    backgroundColor: Colors.deepPurpleAccent,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
              },
              child: const Text("KAYITLARI MÜHÜRLER", style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 14)),
            ),
            const SizedBox(height: 20),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.redAccent.withValues(alpha: 0.6)),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text("MAHZENİ KİLİTLE VE AYRIL", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              onPressed: () async {
                HapticFeedback.vibrate();
                await profileProvider.signOut();
                if (!mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (route) => false,
                );
              },
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildStatMadalyon(String title, String value, IconData icon, Color color) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 22),
              const Spacer(),
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
              Text(title, style: const TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 0.5)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(title, style: const TextStyle(color: Colors.deepPurpleAccent, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 2)),
      ),
    );
  }

  void _confirmCollDelete(BuildContext context, CollectionProvider provider, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E0B36),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("$name Odasını Yık?", style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        content: const Text("Bu odayı silmek, içindeki oyunları serbest bırakır. Emin misin?", style: TextStyle(color: Colors.white54, fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("VAZGEÇ", style: TextStyle(color: Colors.white24))),
          TextButton(
            onPressed: () {
              provider.deleteCollectionGlobally(name);
              Navigator.pop(context);
            },
            child: const Text("ODAYI YIK", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}