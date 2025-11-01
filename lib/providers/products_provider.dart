import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

import '../models/product_model.dart';
import '../models/review_model.dart';

const String _baseUrl = 'https://doandidong-63866-default-rtdb.firebaseio.com/';

class ProductsProvider with ChangeNotifier {
  List<ProductModel> _items = [];
  final String? userId;

  String _searchTerm = '';
  double? _minPrice;
  double? _maxPrice;
  String? _selectedBrand;
  String? _selectedOrigin;

  ProductsProvider(this.userId, List<ProductModel> items) {
    _items = items;
  }
  
  // SỬA Ở ĐÂY: Thêm getters để UI có thể truy cập
  String get searchTerm => _searchTerm;
  double? get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;
  String? get selectedBrand => _selectedBrand;
  String? get selectedOrigin => _selectedOrigin;
  
  List<ProductModel> get allItems => [..._items];

  List<ProductModel> get items {
    List<ProductModel> filteredList = _items.where((product) {
      final titleMatch = _searchTerm.isEmpty || product.title.toLowerCase().contains(_searchTerm.toLowerCase());
      final price = product.price;
      final minPriceMatch = _minPrice == null || price >= _minPrice!;
      final maxPriceMatch = _maxPrice == null || price <= _maxPrice!;
      final brandMatch = _selectedBrand == null || (product.specifications['Thương hiệu']?.toLowerCase() == _selectedBrand!.toLowerCase());
      final originMatch = _selectedOrigin == null || (product.specifications['Xuất xứ']?.toLowerCase() == _selectedOrigin!.toLowerCase());
      
      return titleMatch && minPriceMatch && maxPriceMatch && brandMatch && originMatch;
    }).toList();

    return filteredList;
  }
  
  List<ProductModel> get favoriteItems => items.where((prod) => prod.isFavorite).toList();
  
  ProductModel findById(String id) => _items.firstWhere((prod) => prod.id == id);

  void setFilters({
    String? searchTerm, 
    double? minPrice, 
    double? maxPrice,
    String? brand,
    String? origin,
  }) {
    _searchTerm = searchTerm ?? _searchTerm;
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    _selectedBrand = brand;
    _selectedOrigin = origin;
    notifyListeners();
  }
  
  // ... các hàm còn lại không thay đổi ...

  Future<String?> _getAuthToken() async {
    return await FirebaseAuth.instance.currentUser?.getIdToken();
  }

  Future<void> fetchProducts([bool filterByUser = false]) async {
    final token = await _getAuthToken();
    final String authQuery = token != null ? 'auth=$token' : ''; 

    final filterString = filterByUser ? 'orderBy="creatorId"&equalTo="$userId"' : '';
    var productsUrl = '$_baseUrl/products.json?${authQuery.isNotEmpty ? authQuery : ''}${filterByUser && authQuery.isNotEmpty ? '&' : ''}$filterString';

    try {
      final response = await http.get(Uri.parse(productsUrl));
      final extractedData = json.decode(response.body) as Map<String, dynamic>?;

      if (extractedData == null) {
        _items = [];
        notifyListeners();
        return;
      }

      Map<String, dynamic>? favoriteData;
      if (token != null && userId != null) {
        var favoritesUrl = '$_baseUrl/userFavorites/$userId.json?auth=$token';
        final favoriteResponse = await http.get(Uri.parse(favoritesUrl));
        favoriteData = json.decode(favoriteResponse.body) as Map<String, dynamic>?;
      }
      
      final List<ProductModel> loadedProducts = [];
      extractedData.forEach((productId, productData) {
         loadedProducts.add(
           ProductModel.fromMap(
             productId, 
             productData as Map<String, dynamic>, 
             favoriteData == null ? false : favoriteData[productId] ?? false,
           ),
         );
      });

      _items = loadedProducts;
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  Future<void> addProduct(ProductModel product) async {
    final token = await _getAuthToken();
    if (token == null) {
      throw Exception('Không thể thêm sản phẩm: Vui lòng đăng nhập với tư cách Admin.');
    }

    final url = '$_baseUrl/products.json?auth=$token';

    Map<String, dynamic> variantsMap = {};
    for (var v in product.variants) {
        variantsMap[v.id.isEmpty ? DateTime.now().microsecondsSinceEpoch.toString() : v.id] = v.toMap();
    }

    try {
      final response = await http.post(
        Uri.parse(url),
        body: json.encode({
          'title': product.title,
          'description': product.description,
          'price': product.price, 
          'imageUrl': product.imageUrl,
          'creatorId': userId, 
          'variants': variantsMap.isNotEmpty ? variantsMap : null,
          'originalPrice': product.originalPrice,
          'soldCount': product.soldCount,
          'galleryImages': product.galleryImages,
          'specifications': product.specifications,
        }),
      );

      if (response.statusCode >= 400) {
        throw Exception('Lỗi khi thêm sản phẩm: ${response.statusCode} - ${response.body}');
      }

      final newId = json.decode(response.body)['name'];
      final newProduct = product.copyWith(id: newId, isFavorite: false); 

      _items.add(newProduct);
      notifyListeners();
    } catch (error) {
      rethrow; 
    }
  }

  Future<void> updateProduct(String id, ProductModel newProduct) async {
    final prodIndex = _items.indexWhere((prod) => prod.id == id);
    if (prodIndex < 0) return;

    final token = await _getAuthToken();
    if (token == null) return;
    final url = '$_baseUrl/products/$id.json?auth=$token';
    
    Map<String, dynamic> variantsMap = {};
    for (var v in newProduct.variants) {
        variantsMap[v.id] = v.toMap();
    }

    try {
      final response = await http.patch(
        Uri.parse(url),
        body: json.encode({
          'title': newProduct.title,
          'description': newProduct.description,
          'price': newProduct.price,
          'imageUrl': newProduct.imageUrl,
          'variants': variantsMap.isNotEmpty ? variantsMap : null,
          'originalPrice': newProduct.originalPrice,
          'soldCount': newProduct.soldCount,
          'galleryImages': newProduct.galleryImages,
          'specifications': newProduct.specifications,
        }),
      );
      
      if (response.statusCode >= 400) {
        throw Exception('Lỗi khi cập nhật sản phẩm: ${response.statusCode} - ${response.body}');
      }

      _items[prodIndex] = newProduct;
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  Future<void> deleteProduct(String id) async {
    final token = await _getAuthToken();
    if (token == null) return;
    final url = '$_baseUrl/products/$id.json?auth=$token';

    final existingProductIndex = _items.indexWhere((prod) => prod.id == id);
    if (existingProductIndex < 0) return;

    var existingProduct = _items[existingProductIndex];
    _items.removeAt(existingProductIndex);
    notifyListeners();

    try {
      final response = await http.delete(Uri.parse(url));

      if (response.statusCode >= 400) {
        _items.insert(existingProductIndex, existingProduct);
        notifyListeners();
        throw Exception('Không thể xóa sản phẩm: ${response.statusCode} - ${response.body}');
      }
    } catch (error) {
      _items.insert(existingProductIndex, existingProduct);
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggleFavorite(String productId) async {
    final prodIndex = _items.indexWhere((p) => p.id == productId);
    if (prodIndex < 0) return;

    final product = _items[prodIndex];
    final oldStatus = product.isFavorite;

    product.toggleFavoriteStatus();

    final token = await _getAuthToken();
    if (token == null || userId == null) {
      product.isFavorite = oldStatus;
      notifyListeners();
      return;
    }

    final url = '$_baseUrl/userFavorites/$userId/$productId.json?auth=$token';

    try {
      await http.put(
        Uri.parse(url),
        body: json.encode(product.isFavorite),
      );
    } catch (error) {
      product.isFavorite = oldStatus;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> addReview(String productId, double rating, String comment) async {
    final token = await _getAuthToken();
    if (token == null || userId == null) {
      throw Exception('Vui lòng đăng nhập để gửi đánh giá.');
    }
    
    final url = '$_baseUrl/products/$productId/reviews.json?auth=$token';
    
    final newReview = Review(
      id: '',
      userId: userId!,
      username: FirebaseAuth.instance.currentUser?.email ?? 'Người dùng',
      rating: rating,
      comment: comment,
      dateTime: DateTime.now(),
    );

    try {
      final response = await http.post(
        Uri.parse(url),
        body: json.encode(newReview.toMap()),
      );
      
      if (response.statusCode >= 400) {
        throw Exception('Không thể gửi đánh giá: ${response.body}');
      }
      
      final prodIndex = _items.indexWhere((p) => p.id == productId);
      if(prodIndex != -1) {
        final newReviewId = json.decode(response.body)['name'];
        final updatedReviews = List<Review>.from(_items[prodIndex].reviews)
                                  ..add(
                                    Review(
                                      id: newReviewId,
                                      userId: newReview.userId,
                                      username: newReview.username,
                                      rating: newReview.rating,
                                      comment: newReview.comment,
                                      dateTime: newReview.dateTime,
                                    )
                                  );
        
        _items[prodIndex] = _items[prodIndex].copyWith(reviews: updatedReviews);
        notifyListeners();
      }
    } catch (error) {
      rethrow;
    }
  }
}