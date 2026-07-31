import 'dart:math';
import 'package:flutter/material.dart';
import '../models/card_item.dart';

class DateProvider with ChangeNotifier {
  final List<CardItem> _foodIdeas = [
    CardItem(id: '1', title: 'Makan Seblak Pedas', category: 'food'),
    CardItem(id: '2', title: ' Makan Spaghetti', category: 'food'),
    CardItem(id: '3', title: 'Beli Street Food', category: 'food'),
    CardItem(id: '4', title: 'Berburu Boba & Es Krim ', category: 'food'),
    CardItem(id: '5', title: 'Makan Bakso / Mie Ayam', category: 'food'),
    CardItem(id: '6', title: 'Makan Soto Boyolali', category: 'food'),
    CardItem(id: '7', title: 'Makan Hotways', category: 'food'),
    CardItem(id: '8', title: 'Mam Seafood', category: 'food'),
  ];

  final List<CardItem> _dateIdeas = [
    CardItem(id: '101', title: 'Nonton Bioskop', category: 'date'),
    CardItem(id: '102', title: 'Piknik', category: 'date'),
    CardItem(id: '103', title: 'Timezone', category: 'date'),
    CardItem(id: '104', title: 'Thrift Shopping', category: 'date'),
    CardItem(id: '105', title: 'Museum Date', category: 'date'),
    CardItem(id: '106', title: 'Photobox', category: 'date'),
    CardItem(id: '107', title: 'Jalan Jalan', category: 'date'),
    CardItem(id: '108', title: 'NPS', category: 'date'),
  ];

  CardItem? _selectedCard;
  CardItem? get selectedCard => _selectedCard;

  // 1. Simpan kategori yang dipilih
  String _selectedCategory = 'food';
  String get selectedCategory => _selectedCategory;

  // Fungsi acak kartu
  void getRandomCard(String category) {
    _selectedCategory = category; // Simpan kategori saat ini
    final random = Random();
    if (category == 'food') {
      _selectedCard = _foodIdeas[random.nextInt(_foodIdeas.length)];
    } else {
      _selectedCard = _dateIdeas[random.nextInt(_dateIdeas.length)];
    }
    notifyListeners();
  }
}