import 'package:flutter/material.dart';

class ShopItemModel {
  final String id;
  final String name;
  final int price;
  final Color primaryColor;
  final Color secondaryColor;
  final String type; // 'ball' or 'paddle'
  final IconData icon;

  ShopItemModel({
    required this.id,
    required this.name,
    required this.price,
    required this.primaryColor,
    required this.secondaryColor,
    required this.type,
    required this.icon,
  });
}

class ShopData {
  static List<ShopItemModel> ballSkins = [
    ShopItemModel(
      id: 'ball_cyan',
      name: 'Neon Cyan',
      price: 0,
      primaryColor: const Color(0xFF00F0FF),
      secondaryColor: const Color(0xFF0088FF),
      type: 'ball',
      icon: Icons.sports_baseball,
    ),
    ShopItemModel(
      id: 'ball_lava',
      name: 'Lava Pink',
      price: 200,
      primaryColor: const Color(0xFFFF007F),
      secondaryColor: const Color(0xFFFF6600),
      type: 'ball',
      icon: Icons.local_fire_department,
    ),
    ShopItemModel(
      id: 'ball_gold',
      name: 'Golden Plasma',
      price: 500,
      primaryColor: const Color(0xFFFFE600),
      secondaryColor: const Color(0xFFFF9900),
      type: 'ball',
      icon: Icons.star,
    ),
    ShopItemModel(
      id: 'ball_violet',
      name: 'Electric Violet',
      price: 800,
      primaryColor: const Color(0xFF9D00FF),
      secondaryColor: const Color(0xFFFF00CC),
      type: 'ball',
      icon: Icons.bolt,
    ),
  ];

  static List<ShopItemModel> paddleSkins = [
    ShopItemModel(
      id: 'paddle_cyan',
      name: 'Cyber Shield',
      price: 0,
      primaryColor: const Color(0xFF00F0FF),
      secondaryColor: const Color(0xFF0055FF),
      type: 'paddle',
      icon: Icons.shield,
    ),
    ShopItemModel(
      id: 'paddle_gold',
      name: 'Imperial Gold',
      price: 400,
      primaryColor: const Color(0xFFFFE600),
      secondaryColor: const Color(0xFFFF8800),
      type: 'paddle',
      icon: Icons.military_tech,
    ),
    ShopItemModel(
      id: 'paddle_neon',
      name: 'Hyper Pink',
      price: 750,
      primaryColor: const Color(0xFFFF007F),
      secondaryColor: const Color(0xFF9D00FF),
      type: 'paddle',
      icon: Icons.verified_user,
    ),
  ];
}
