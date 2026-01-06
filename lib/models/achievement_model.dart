import 'package:flutter/material.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon; // String yerine doğrudan IconData tutmak UI'da işini kolaylaştırır
  final int rarity; // 0: Bronz, 1: Gümüş, 2: Altın, 3: Kuzgun
  bool isUnlocked;
  DateTime? unlockDate;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.rarity,
    this.isUnlocked = false,
    this.unlockDate,
  });

// Not: Başarımların tamamını kod içinde tanımlayacağımız için
// (AchievementProvider'daki liste gibi), bu model daha çok
// UI'da veriyi taşımak için kullanılacak.
}