// lib/providers/auth_provider.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../models/address_model.dart';
import '../models/card_model.dart'; // <-- 1. IMPORT MODEL MỚI

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final String _adminUserId = 'YFUGStKdYJT5t3r2eie8ClA7FWr2';

  List<Address> _addresses = [];
  List<CardModel> _cards = []; // <-- 2. THÊM DANH SÁCH THẺ

  // ===== GETTERS =====
  bool get isAuth => _auth.currentUser != null;
  String? get userId => _auth.currentUser?.uid;
  String? get userEmail => _auth.currentUser?.email;
  bool get isAdmin => _auth.currentUser?.uid == _adminUserId;
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  List<Address> get addresses => [..._addresses];
  List<CardModel> get cards => [..._cards]; // <-- 3. THÊM GETTER CHO THẺ

  // ===== TOKEN =====
  Future<String?> _getAuthToken() async {
    return await _auth.currentUser?.getIdToken();
  }

  // ==================================================
  // 🔐 XÁC THỰC NGƯỜI DÙNG
  // ==================================================

  // Đăng ký tài khoản mới
  Future<void> signUp(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      notifyListeners();
    } on FirebaseAuthException catch (e) {
      debugPrint('SIGNUP ERROR: ${e.code} - ${e.message}');
      rethrow; // để AuthScreen hiển thị dialog lỗi
    } catch (e) {
      debugPrint('UNKNOWN SIGNUP ERROR: $e');
      rethrow;
    }
  }

  // Đăng nhập
  Future<void> logIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      notifyListeners();
    } on FirebaseAuthException catch (e) {
      debugPrint('LOGIN ERROR: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('UNKNOWN LOGIN ERROR: $e');
      rethrow;
    }
  }

  // Đăng xuất
  Future<void> logOut() async {
    await _auth.signOut();
    _addresses = [];
    _cards = []; // <-- 4. XÓA THẺ KHI ĐĂNG XUẤT
    notifyListeners();
  }

  // Quên mật khẩu
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      debugPrint('RESET PASSWORD ERROR: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('UNKNOWN RESET ERROR: $e');
      rethrow;
    }
  }

  // ==================================================
  // 🏠 QUẢN LÝ SỔ ĐỊA CHỈ
  // ==================================================

  // 1. Tải danh sách địa chỉ
  Future<void> fetchAddresses() async {
    if (userId == null) return;
    final token = await _getAuthToken();
    final url = Uri.parse(
        'https://doandidong-63866-default-rtdb.firebaseio.com/users/$userId/addresses.json?auth=$token');

    try {
      final response = await http.get(url);
      final extractedData =
          json.decode(response.body) as Map<String, dynamic>?;
      if (extractedData == null) {
        _addresses = [];
        notifyListeners();
        return;
      }

      final List<Address> loadedAddresses = [];
      extractedData.forEach((addressId, addressData) {
        loadedAddresses.add(Address.fromMap(addressId, addressData));
      });

      _addresses = loadedAddresses;
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  // 2. Thêm địa chỉ mới
  Future<void> addAddress(Address newAddress) async {
    if (userId == null) return;
    final token = await _getAuthToken();
    final url = Uri.parse(
        'https://doandidong-63866-default-rtdb.firebaseio.com/users/$userId/addresses.json?auth=$token');

    try {
      final response = await http.post(
        url,
        body: json.encode(newAddress.toMap()),
      );

      final responseData = json.decode(response.body);
      final generatedId = responseData['name'];

      _addresses.add(newAddress.copyWith(id: generatedId));
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  // 3. Cập nhật địa chỉ
  Future<void> updateAddress(Address updatedAddress) async {
    final addressIndex =
        _addresses.indexWhere((addr) => addr.id == updatedAddress.id);
    if (addressIndex < 0) return;

    if (userId == null) return;
    final token = await _getAuthToken();
    final url = Uri.parse(
        'https://doandidong-63866-default-rtdb.firebaseio.com/users/$userId/addresses/${updatedAddress.id}.json?auth=$token');

    try {
      await http.patch(
        url,
        body: json.encode(updatedAddress.toMap()),
      );
      _addresses[addressIndex] = updatedAddress;
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  // 4. Xóa địa chỉ
  Future<void> deleteAddress(String addressId) async {
    final addressIndex =
        _addresses.indexWhere((addr) => addr.id == addressId);
    if (addressIndex < 0) return;

    var existingAddress = _addresses[addressIndex];
    _addresses.removeAt(addressIndex);
    notifyListeners();

    if (userId == null) return;
    final token = await _getAuthToken();
    final url = Uri.parse(
        'https://doandidong-63866-default-rtdb.firebaseio.com/users/$userId/addresses/$addressId.json?auth=$token');

    final response = await http.delete(url);

    if (response.statusCode >= 400) {
      // Nếu xóa thất bại, thêm lại vào danh sách và báo lỗi
      _addresses.insert(addressIndex, existingAddress);
      notifyListeners();
      throw Exception('Không thể xóa địa chỉ.');
    }
  }

  // ==================================================
  // 💳 QUẢN LÝ THẺ TÍN DỤNG (MỚI)
  // ==================================================

  // 1. Tải danh sách thẻ
  Future<void> fetchCards() async {
    if (userId == null) return;
    final token = await _getAuthToken();
    final url = Uri.parse(
        'https://doandidong-63866-default-rtdb.firebaseio.com/users/$userId/cards.json?auth=$token');

    try {
      final response = await http.get(url);
      final extractedData =
          json.decode(response.body) as Map<String, dynamic>?;
      if (extractedData == null) {
        _cards = [];
        notifyListeners();
        return;
      }

      final List<CardModel> loadedCards = [];
      extractedData.forEach((cardId, cardData) {
        loadedCards.add(CardModel.fromMap(cardId, cardData));
      });

      _cards = loadedCards;
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  // 2. Thêm thẻ mới
  Future<void> addCard(CardModel newCard) async {
    if (userId == null) return;
    final token = await _getAuthToken();
    final url = Uri.parse(
        'https://doandidong-63866-default-rtdb.firebaseio.com/users/$userId/cards.json?auth=$token');

    try {
      final response = await http.post(
        url,
        body: json.encode(newCard.toMap()),
      );

      final responseData = json.decode(response.body);
      final generatedId = responseData['name'];

      _cards.add(newCard.copyWith(id: generatedId));
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  // 3. Xóa thẻ
  Future<void> deleteCard(String cardId) async {
    final cardIndex =
        _cards.indexWhere((card) => card.id == cardId);
    if (cardIndex < 0) return;

    var existingCard = _cards[cardIndex];
    _cards.removeAt(cardIndex);
    notifyListeners();

    if (userId == null) return;
    final token = await _getAuthToken();
    final url = Uri.parse(
        'https://doandidong-63866-default-rtdb.firebaseio.com/users/$userId/cards/$cardId.json?auth=$token');

    final response = await http.delete(url);

    if (response.statusCode >= 400) {
      // Nếu xóa thất bại, thêm lại vào danh sách và báo lỗi
      _cards.insert(cardIndex, existingCard);
      notifyListeners();
      throw Exception('Không thể xóa thẻ.');
    }
  }
}