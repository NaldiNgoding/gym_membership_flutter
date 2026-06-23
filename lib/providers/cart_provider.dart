import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/membership_model.dart';

class CartProvider with ChangeNotifier {
  final List<Membership> _cartItems = [];

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _db = FirebaseDatabase.instance.ref();


  List<Membership> get cartItems => List.unmodifiable(_cartItems);

  int get itemCount => _cartItems.length;

  double get totalAmount =>
      _cartItems.fold(0.0, (sum, item) => sum + item.price);


  void addToCart(Membership membership) {

    final exists = _cartItems.any((item) => item.id == membership.id);
    if (exists) return;

    _cartItems.clear(); // 1 membership aktif (penting secara bisnis)
    _cartItems.add(membership);
    notifyListeners();
  }


  void removeFromCart(String membershipId) {
    _cartItems.removeWhere((item) => item.id == membershipId);
    notifyListeners();
  }


  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }


  bool isInCart(String membershipId) {
    return _cartItems.any((item) => item.id == membershipId);
  }


  Future<void> checkout() async {
    if (_cartItems.isEmpty) {
      throw Exception('Keranjang kosong');
    }

    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User belum login');
    }

    final membership = _cartItems.first;
    final uid = user.uid;
    final now = DateTime.now();

    final durationDays = _membershipDuration(membership.name);
    final endDate = now.add(Duration(days: durationDays));

    try {

      await _db.child('users/$uid/activeMembership').set({
        'membershipId': membership.id,
        'name': membership.name,
        'price': membership.price,
        'startDate': now.millisecondsSinceEpoch,
        'endDate': endDate.millisecondsSinceEpoch,
      });


      await _db.child('users/$uid/transactions').push().set({
        'membershipId': membership.id,
        'name': membership.name,
        'price': membership.price,
        'date': now.millisecondsSinceEpoch,
      });

      clearCart();
    } catch (e) {
      throw Exception('Checkout gagal');
    }
  }


  int _membershipDuration(String name) {
    switch (name.toLowerCase()) {
      case 'silver':
        return 30;
      case 'gold':
        return 90;
      case 'platinum':
        return 120;
      default:
        return 30;
    }
  }
}
