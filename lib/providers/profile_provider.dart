import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';

class ProfileProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  StreamSubscription? _userSubscription;

  String _userName = "Raven Keeper";
  String _userPhoto = "";
  String _userRank = "Mahzen Çırağı";
  int _friendCount = 0;

  String get userName => _userName;
  String get userPhoto => _userPhoto;
  String get userRank => _userRank;
  int get friendCount => _friendCount;
  User? get currentUser => _auth.currentUser;

  // --- GERÇEK ZAMANLI DİNLEYİCİ ---
  void startUserProfileListener() {
    final User? user = _auth.currentUser;
    if (user == null) return;

    _userSubscription?.cancel();
    _userSubscription = _db.collection('users').doc(user.uid).snapshots().listen((doc) {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        _userName = data['name'] ?? "Muhafız";
        _userPhoto = data['photoUrl'] ?? "";
        _userRank = data['rank'] ?? "Mahzen Çırağı";
        _friendCount = (data['friends'] as List?)?.length ?? 0;
        notifyListeners();
      }
    }, onError: (e) => debugPrint("Profil dinleme hatası: $e"));
  }

  Future<void> loadUserProfile() async {
    startUserProfileListener();
  }

  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      startUserProfileListener();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signUp(String email, String password, String name) async {
    try {
      UserCredential res = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      await _db.collection('users').doc(res.user!.uid).set({
        'uid': res.user!.uid,
        'name': name,
        'email': email,
        'photoUrl': "",
        'rank': 'Mahzen Çırağı',
        'friends': [],
        'achievements': [],
        'createdAt': FieldValue.serverTimestamp(),
      });
      startUserProfileListener();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    _userSubscription?.cancel();
    await _auth.signOut();
    _userName = "Raven Keeper";
    _userPhoto = "";
    _userRank = "Mahzen Çırağı";
    _friendCount = 0;
    notifyListeners();
  }

  Future<void> updateProfile(String name, String photoPath) async {
    final User? user = _auth.currentUser;
    if (user == null) return;
    await _db.collection('users').doc(user.uid).update({
      'name': name,
      'photoUrl': photoPath,
    });
  }

  Future<void> updateRank(int gameCount) async {
    String newRank = "Mahzen Çırağı";
    if (gameCount >= 100) newRank = "Mahzen Lordu";
    else if (gameCount >= 50) newRank = "Efsanevi Muhafız";
    else if (gameCount >= 25) newRank = "Kuzgun Efendisi";
    else if (gameCount >= 10) newRank = "Kıdemli Arşivci";
    else if (gameCount >= 5) newRank = "Mahzen Kalfası";

    final User? user = _auth.currentUser;
    if (user != null && _userRank != newRank) {
      try {
        await _db.collection('users').doc(user.uid).update({'rank': newRank});
        // Yerel değişkeni güncelliyoruz ki dinleyici tetiklenene kadar UI güncel kalsın
        _userRank = newRank;
        notifyListeners();
      } catch (e) {
        debugPrint("Rütbe güncellenirken hata: $e");
      }
    }
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }
}