import 'dart:ui';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/collection_model.dart';
import '../providers/collection_provider.dart';

class GameDetailScreen extends StatefulWidget {
  final GameItem game;
  const GameDetailScreen({super.key, required this.game});

  @override
  State<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends State<GameDetailScreen> {
  late TextEditingController _thoughtsController;
  late double _rating;
  late bool _isFavorite;
  late bool _isCrested; // MÜHÜR: Kuzgun Nişanı Durumu
  late String _currentStatus;

  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _slideshowTimer;

  @override
  void initState() {
    super.initState();
    _thoughtsController = TextEditingController(text: widget.game.thoughts);
    _rating = widget.game.userRating;
    _isFavorite = widget.game.isFavorite;
    _isCrested = widget.game.isCrested; // MÜHÜR: Modelden çekiyoruz
    _currentStatus = widget.game.status;
    _startSlideshow();
  }

  void _startSlideshow() {
    if (widget.game.screenshots.length > 1) {
      _slideshowTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
        if (_pageController.hasClients) {
          int nextPage = _currentPage + 1;
          if (nextPage >= widget.game.screenshots.length) nextPage = 0;
          _pageController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOutCubic,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _slideshowTimer?.cancel();
    _thoughtsController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildTimeline() {
    final dateFormat = DateFormat('dd MMMM yyyy, HH:mm', 'tr_TR');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("MÜHÜR GEÇMİŞİ"),
        const SizedBox(height: 20),
        _buildTimelineItem(
          icon: Icons.auto_awesome_rounded,
          title: "Mahzene Kabul Edildi",
          date: dateFormat.format(widget.game.createdAt.toDate()),
          isLast: false,
        ),
        _buildTimelineItem(
          icon: Icons.history_edu_rounded,
          title: "Son Mühür Güncellemesi",
          date: "Kayıtlar Hazırlanıyor...",
          isLast: true,
          color: Colors.blueAccent,
        ),
      ],
    );
  }

  Widget _buildTimelineItem({
    required IconData icon,
    required String title,
    required String date,
    bool isLast = false,
    Color color = Colors.deepPurpleAccent
  }) {
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: color.withValues(alpha: 0.3))
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              if (!isLast) Expanded(child: Container(width: 2, color: Colors.white10)),
            ],
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                Text(date, style: const TextStyle(color: Colors.white38, fontSize: 11)),
                const SizedBox(height: 25),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPicker() {
    // MÜHÜR: Platin buradan kaldırıldı, Kuzgun Nişanı artık bağımsız bir buton.
    final List<Map<String, dynamic>> statuses = [
      {'label': 'Aktif', 'icon': Icons.bolt_rounded, 'color': Colors.greenAccent},
      {'label': 'Başladım', 'icon': Icons.play_arrow_rounded, 'color': Colors.amber},
      {'label': 'Bitirdim', 'icon': Icons.check_circle_rounded, 'color': Colors.blueAccent},
      {'label': 'Yarıda', 'icon': Icons.pause_circle_rounded, 'color': Colors.redAccent},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("MACERA DURUMU"),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: statuses.map((status) {
              bool isSelected = _currentStatus == status['label'];
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _currentStatus = status['label']);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? status['color'].withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: isSelected ? status['color'] : Colors.white.withValues(alpha: 0.05), width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(status['icon'], color: isSelected ? status['color'] : Colors.white24, size: 18),
                      const SizedBox(width: 8),
                      Text(status['label'], style: TextStyle(color: isSelected ? Colors.white : Colors.white24, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  void _showCollectionDialog() {
    final provider = context.read<CollectionProvider>();
    final TextEditingController newCollController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E0B36),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Koleksiyon Seç", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...provider.allCollections.map((coll) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(coll, style: const TextStyle(color: Colors.white70)),
                  leading: const Icon(Icons.auto_awesome_motion_rounded, color: Colors.deepPurpleAccent),
                  onTap: () async {
                    HapticFeedback.lightImpact();
                    List<dynamic> current = List.from(widget.game.collections);
                    if (!current.contains(coll)) current.add(coll);
                    await provider.updateGame(widget.game.id, {'collections': current});
                    if (!mounted) return;
                    Navigator.pop(context);
                  },
                )),
                const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(color: Colors.white10)),
                TextField(
                  controller: newCollController,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: "Yeni Koleksiyon İsmi...",
                    hintStyle: const TextStyle(color: Colors.white24),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.05),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () async {
                    if (newCollController.text.isNotEmpty) {
                      HapticFeedback.mediumImpact();
                      List<dynamic> current = List.from(widget.game.collections);
                      current.add(newCollController.text);
                      await provider.updateGame(widget.game.id, {'collections': current});
                      if (!mounted) return;
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("YENİ OLUŞTUR VE EKLE", style: TextStyle(color: Colors.deepPurpleAccent, fontWeight: FontWeight.bold)),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.03))
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.deepPurpleAccent, size: 14),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(title, style: const TextStyle(color: Colors.deepPurpleAccent, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 2));
  }

  @override
  Widget build(BuildContext context) {
    final galleryItems = widget.game.screenshots.isEmpty ? [widget.game.imageUrl] : widget.game.screenshots;

    return Scaffold(
      backgroundColor: const Color(0xFF0F041A),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 420,
            pinned: true,
            backgroundColor: const Color(0xFF0F041A),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(widget.game.imageUrl, fit: BoxFit.cover),
                  ClipRect(
                      child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                          child: Container(color: Colors.black.withValues(alpha: 0.5))
                      )
                  ),
                  Center(
                    child: Container(
                      height: 240, width: MediaQuery.of(context).size.width * 0.88,
                      margin: const EdgeInsets.only(top: 40),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [BoxShadow(color: Colors.deepPurpleAccent.withValues(alpha: 0.2), blurRadius: 30, spreadRadius: 2)]
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(25),
                        child: PageView.builder(
                          controller: _pageController,
                          onPageChanged: (int page) => setState(() => _currentPage = page),
                          itemCount: galleryItems.length,
                          itemBuilder: (context, index) => Image.network(galleryItems[index], fit: BoxFit.cover),
                        ),
                      ),
                    ),
                  ),
                  Container(
                      decoration: const BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Color(0xFF0F041A)]
                          )
                      )
                  ),
                ],
              ),
            ),
            actions: [
              // MÜHÜR: Kuzgun Nişanı Butonu
              CircleAvatar(
                  backgroundColor: Colors.black38,
                  child: IconButton(
                    icon: Icon(_isCrested ? Icons.auto_awesome_rounded : Icons.auto_awesome_outlined,
                        color: _isCrested ? Colors.amberAccent : Colors.white24),
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      setState(() => _isCrested = !_isCrested);
                    },
                    tooltip: "Kuzgun Nişanı",
                  )
              ),
              const SizedBox(width: 10),
              CircleAvatar(
                  backgroundColor: Colors.black38,
                  child: IconButton(
                      icon: Icon(_isFavorite ? Icons.favorite_rounded : Icons.favorite_outline_rounded, color: Colors.redAccent),
                      onPressed: () { HapticFeedback.mediumImpact(); setState(() => _isFavorite = !_isFavorite); }
                  )
              ),
              const SizedBox(width: 16),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Text(widget.game.name, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white)),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                          children: [
                            _buildInfoBadge(Icons.business_rounded, widget.game.developer ?? "Bilinmiyor"),
                            const SizedBox(width: 10),
                            _buildInfoBadge(Icons.event_note_rounded, widget.game.releaseDate ?? "N/A"),
                            const SizedBox(width: 10),
                            _buildInfoBadge(Icons.assessment_rounded, "MC: ${widget.game.metacritic}")
                          ]
                      )
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.game.genres.map((g) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                              color: Colors.deepPurpleAccent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.deepPurpleAccent.withValues(alpha: 0.3))
                          ),
                          child: Text(g, style: const TextStyle(color: Colors.deepPurpleAccent, fontSize: 11, fontWeight: FontWeight.bold)))).toList()
                  ),

                  const SizedBox(height: 35),
                  _buildStatusPicker(),

                  const SizedBox(height: 35),
                  _buildSectionHeader("MAHZEN PUANI"),
                  const SizedBox(height: 15),
                  Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.03),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.05))
                      ),
                      child: Column(
                          children: [
                            Slider(
                                value: _rating, min: 0, max: 5, divisions: 50,
                                activeColor: Colors.deepPurpleAccent, inactiveColor: Colors.white10,
                                onChanged: (val) { if (val != _rating) HapticFeedback.selectionClick(); setState(() => _rating = val); }
                            ),
                            Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.star_rounded, color: Colors.amber, size: 28),
                                  const SizedBox(width: 8),
                                  Text(_rating.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                                  const Text(" / 5.0", style: TextStyle(color: Colors.white24, fontSize: 16))
                                ]
                            )
                          ]
                      )
                  ),

                  const SizedBox(height: 30),
                  _buildSectionHeader("MÜHÜRLÜ DÜŞÜNCELER"),
                  const SizedBox(height: 15),
                  TextField(
                      controller: _thoughtsController,
                      maxLines: 4,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.03),
                          hintText: "Bu macera hakkında ne düşünüyorsun?",
                          hintStyle: const TextStyle(color: Colors.white24),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: Colors.deepPurpleAccent))
                      )
                  ),

                  const SizedBox(height: 30),
                  _buildTimeline(),

                  const SizedBox(height: 30),
                  OutlinedButton.icon(
                      onPressed: _showCollectionDialog,
                      icon: const Icon(Icons.folder_special_rounded, size: 20),
                      label: const Text("KOLEKSİYONLARINI DÜZENLE"),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          side: const BorderSide(color: Colors.white10),
                          minimumSize: const Size(double.infinity, 55),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))
                      )
                  ),

                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurpleAccent,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 60),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        elevation: 10,
                        shadowColor: Colors.deepPurpleAccent.withValues(alpha: 0.4)
                    ),
                    onPressed: () async {
                      HapticFeedback.heavyImpact();
                      // Firestore mühürleme işlemi
                      await context.read<CollectionProvider>().updateGame(widget.game.id, {
                        'thoughts': _thoughtsController.text,
                        'userRating': _rating,
                        'isFavorite': _isFavorite,
                        'isCrested': _isCrested, // MÜHÜR: Nişan durumunu kaydediyoruz
                        'status': _currentStatus,
                      });
                      if (!mounted) return;
                      Navigator.pop(context);
                    },
                    child: const Text("DEĞİŞİKLİKLERİ MÜHÜRLE", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1.2)),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}