import 'package:flutter/material.dart';

class CategoryStyle {
  static IconData getIconByName(String iconName) {
    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant;
      case 'bus':
        return Icons.directions_bus;
      case 'movie':
        return Icons.movie;
      case 'health':
        return Icons.favorite;
      case 'school':
        return Icons.school;
      case 'shopping':
        return Icons.shopping_cart;
      case 'home':
        return Icons.home;
      case 'phone':
        return Icons.phone_android;
      case 'sports':
        return Icons.sports_soccer;
      case 'more':
        return Icons.more_horiz;
      default:
        return Icons.category;
    }
  }
}
