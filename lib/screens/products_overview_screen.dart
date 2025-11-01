// lib/screens/products_overview_screen.dart

import 'package:flutter/material.dart' hide Badge; 
import 'package:provider/provider.dart';
import '../widgets/product_grid.dart';
import '../widgets/badge.dart';
import '../widgets/app_drawer.dart';
import '../providers/cart_provider.dart';
import '../providers/products_provider.dart';
import '../screens/cart_screen.dart';
import './profile_screen.dart';

class ProductsOverviewScreen extends StatefulWidget {
  const ProductsOverviewScreen({super.key});

  @override
  State<ProductsOverviewScreen> createState() => _ProductsOverviewScreenState();
}

class _ProductsOverviewScreenState extends State<ProductsOverviewScreen> {
  var _showOnlyFavorites = false; 
  var _isInit = true;
  var _isLoading = false;

  @override
  void didChangeDependencies() {
    if (_isInit) {
      setState(() => _isLoading = true);
      Provider.of<ProductsProvider>(context, listen: false).fetchProducts().then((_) {
        if (mounted) setState(() => _isLoading = false);
      });
    }
    _isInit = false;
    super.didChangeDependencies();
  }

  Future<void> _refreshProducts(BuildContext context) async {
    await Provider.of<ProductsProvider>(context, listen: false).fetchProducts();
  }

  void _openFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => const FilterDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1B2A), 
        elevation: 0,
        
        title: Text(
          _showOnlyFavorites ? 'Sản phẩm Yêu thích' : 'Di Động Đồng Hồ',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 0.8,
            color: Color(0xFFC6A664), 
          ),
        ),

        iconTheme: const IconThemeData(
          color: Color(0xFFC6A664), 
        ),
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.person_outline),
          //   tooltip: 'Tài khoản',
          //   color: Color(0xFFC6A664),
          //   onPressed: () {
          //     Navigator.of(context).pushNamed(ProfileScreen.routeName);
          //   },
          // ),
          IconButton(
            icon: const Icon(Icons.filter_alt_rounded),
            tooltip: 'Lọc sản phẩm',
            color: Color(0xFFC6A664),
            onPressed: () => _openFilterDialog(context),
          ),

          IconButton(
            icon: Icon(_showOnlyFavorites ? Icons.favorite : Icons.favorite_border_outlined),
            tooltip: 'Yêu thích',
            color: const Color(0xFFC6A664),
            onPressed: () {
              setState(() {
                _showOnlyFavorites = !_showOnlyFavorites;
              });
            },
          ),

          Consumer<CartProvider>(
            builder: (_, cart, ch) => Badge(
              value: cart.itemCount.toString(),
              child: ch!,
            ),
            child: IconButton(
              icon: const Icon(Icons.shopping_cart_outlined, color: Color(0xFFC6A664)),
              tooltip: 'Giỏ hàng',
              onPressed: () {
                Navigator.of(context).pushNamed(CartScreen.routeName);
              },
            ),
          ),
        ],
      ),

      drawer: const AppDrawer(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromARGB(70, 47, 49, 128), Color.fromARGB(225, 133, 109, 1)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Search Bar ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 196, 195, 195),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded, color: Color.fromARGB(255, 158, 158, 158)),
                      hintText: 'Tìm kiếm sản phẩm...',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onChanged: (value) {
                      Provider.of<ProductsProvider>(context, listen: false)
                          .setFilters(searchTerm: value);
                    },
                  ),
                ),
              ),

              // --- Danh sách sản phẩm ---
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: () => _refreshProducts(context),
                        child: Consumer<ProductsProvider>(
                          builder: (ctx, productData, _) => ProductGrid(
                            showFavorites: _showOnlyFavorites,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Dialog Bộ lọc sang trọng ---
class FilterDialog extends StatefulWidget {
  const FilterDialog({super.key});
  @override
  State<FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  late TextEditingController _minPriceController;
  late TextEditingController _maxPriceController;
  String? _selectedBrand;
  String? _selectedOrigin;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<ProductsProvider>(context, listen: false);
    _minPriceController = TextEditingController(text: provider.minPrice?.toString() ?? '');
    _maxPriceController = TextEditingController(text: provider.maxPrice?.toString() ?? '');
    _selectedBrand = provider.selectedBrand;
    _selectedOrigin = provider.selectedOrigin;
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsProvider = Provider.of<ProductsProvider>(context, listen: false);
    final brands = productsProvider.allItems
        .map((p) => p.specifications['Thương hiệu'])
        .where((b) => b != null && b.isNotEmpty)
        .toSet()
        .toList();
    final origins = productsProvider.allItems
        .map((p) => p.specifications['Xuất xứ'])
        .where((o) => o != null && o.isNotEmpty)
        .toSet()
        .toList();

    // Kiểm tra xem lựa chọn cũ có còn tồn tại trong danh sách mới không
    final validOrigins = [null, ...origins];
    if (!validOrigins.contains(_selectedOrigin)) {
      _selectedOrigin = null;
    }

    final validBrands = [null, ...brands];
    if (!validBrands.contains(_selectedBrand)) {
      _selectedBrand = null;
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.tune_rounded, size: 40, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 10),
            Text(
              'Bộ lọc sản phẩm',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.9),
              ),
            ),
            const SizedBox(height: 20),

            // --- Thương hiệu ---
            DropdownButtonFormField<String>(
              value: _selectedBrand,
              hint: const Text('Chọn thương hiệu'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Tất cả')),
                ...brands.map((b) => DropdownMenuItem(value: b, child: Text(b!))),
              ],
              onChanged: (v) => setState(() => _selectedBrand = v),
              decoration: InputDecoration(
                labelText: 'Thương hiệu',
                labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.black12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // --- Xuất xứ ---
            DropdownButtonFormField<String>(
              value: _selectedOrigin,
              hint: const Text('Chọn xuất xứ'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Tất cả')),
                ...origins.map((o) => DropdownMenuItem(value: o, child: Text(o!))),
              ],
              onChanged: (v) => setState(() => _selectedOrigin = v),
              decoration: InputDecoration(
                labelText: 'Xuất xứ',
                labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.black12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // --- Khoảng giá ---
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minPriceController,
                    decoration: InputDecoration(
                      labelText: 'Giá từ (₫)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.black12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _maxPriceController,
                    decoration: InputDecoration(
                      labelText: 'Giá đến (₫)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.black12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // ❌ Xóa bộ lọc
                TextButton(
                  onPressed: () {
                    productsProvider.setFilters(
                      searchTerm: '',
                      minPrice: null,
                      maxPrice: null,
                      brand: null,
                      origin: null,
                    );
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'XÓA BỘ LỌC',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                    ),
                  ),
                ),

                // ✅ Áp dụng bộ lọc
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                  onPressed: () {
                    productsProvider.setFilters(
                      minPrice: double.tryParse(_minPriceController.text),
                      maxPrice: double.tryParse(_maxPriceController.text),
                      brand: _selectedBrand,
                      origin: _selectedOrigin,
                    );
                    Navigator.of(context).pop();
                  },
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFC6A664), // vàng gold
                          Color(0xFF1B263B), // navy xanh đậm
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_rounded, color: Colors.white, size: 20),
                          SizedBox(width: 6),
                          Text(
                            'ÁP DỤNG',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}