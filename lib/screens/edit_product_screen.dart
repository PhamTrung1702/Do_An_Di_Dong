import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/products_provider.dart';
import '../models/product_model.dart';
import '../models/product_variant.dart'; // Thêm import này

class EditProductScreen extends StatefulWidget {
  static const routeName = '/edit-product';

  const EditProductScreen({super.key});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _priceFocusNode = FocusNode();
  final _descriptionFocusNode = FocusNode();
  final _imageUrlController = TextEditingController();
  final _imageUrlFocusNode = FocusNode();
  final _form = GlobalKey<FormState>();

  var _editedProduct = ProductModel(
    id: '',
    title: '',
    price: 0,
    description: '',
    imageUrl: '',
  );

  var _initValues = {
    'title': '',
    'description': '',
    'price': '',
    'imageUrl': '',
    'originalPrice': '',
    'soldCount': '0',
  };
  var _isInit = true;
  var _isLoading = false;
  List<ProductVariant> _currentVariants = [];
  
  List<String> _galleryImages = [];
  Map<String, String> _specifications = {};

  final _originalPriceController = TextEditingController();
  final _soldCountController = TextEditingController();
  final _galleryImageController = TextEditingController();
  final _specKeyController = TextEditingController();
  final _specValueController = TextEditingController();

  @override
  void initState() {
    _imageUrlFocusNode.addListener(_updateImageUrl);
    super.initState();
  }

  @override
  void didChangeDependencies() {
    if (_isInit) {
      final productId = ModalRoute.of(context)?.settings.arguments as String?;
      if (productId != null) {
        _editedProduct =
            Provider.of<ProductsProvider>(context, listen: false).findById(productId);
        _initValues = {
          'title': _editedProduct.title,
          'description': _editedProduct.description,
          'price': _editedProduct.price.toString(),
          'imageUrl': '',
          'originalPrice': _editedProduct.originalPrice?.toString() ?? '',
          'soldCount': _editedProduct.soldCount.toString(),
        };
        _imageUrlController.text = _editedProduct.imageUrl;
        _originalPriceController.text = _initValues['originalPrice']!;
        _soldCountController.text = _initValues['soldCount']!;
        _currentVariants = List.from(_editedProduct.variants); // Tạo bản sao
        _galleryImages = List.from(_editedProduct.galleryImages);
        _specifications = Map.from(_editedProduct.specifications);
      }
    }
    _isInit = false;
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    _imageUrlFocusNode.removeListener(_updateImageUrl);
    _priceFocusNode.dispose();
    _descriptionFocusNode.dispose();
    _imageUrlController.dispose();
    _imageUrlFocusNode.dispose();
    _originalPriceController.dispose();
    _soldCountController.dispose();
    _galleryImageController.dispose();
    _specKeyController.dispose();
    _specValueController.dispose();
    super.dispose();
  }

  void _updateImageUrl() { if (!_imageUrlFocusNode.hasFocus) { setState(() {}); } }
  
  // ======================= PHẦN CODE ĐÃ ĐƯỢC CẬP NHẬT =======================
  void _openVariantDialog([ProductVariant? existingVariant]) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existingVariant?.name ?? '');
    final stockController = TextEditingController(text: existingVariant?.stock.toString() ?? '');
    final isEditing = existingVariant != null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEditing ? 'Sửa Biến thể' : 'Thêm Biến thể'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Tên biến thể (VD: Màu Xanh)'),
                validator: (value) => (value == null || value.isEmpty) ? 'Vui lòng nhập tên.' : null,
              ),
              TextFormField(
                controller: stockController,
                decoration: const InputDecoration(labelText: 'Số lượng tồn kho'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Vui lòng nhập số lượng.';
                  if (int.tryParse(value) == null) return 'Vui lòng nhập số hợp lệ.';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Hủy'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          ElevatedButton(
            child: const Text('Lưu'),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                setState(() {
                  if (isEditing) {
                    final index = _currentVariants.indexWhere((v) => v.id == existingVariant.id);
                    if (index != -1) {
                      _currentVariants[index] = existingVariant.copyWith(
                        name: nameController.text,
                        stock: int.parse(stockController.text),
                      );
                    }
                  } else {
                    _currentVariants.add(ProductVariant(
                      id: DateTime.now().toIso8601String(), // ID tạm thời
                      name: nameController.text,
                      stock: int.parse(stockController.text),
                    ));
                  }
                });
                Navigator.of(ctx).pop();
              }
            },
          ),
        ],
      ),
    );
  }

  void _deleteVariant(String id) {
    setState(() {
      _currentVariants.removeWhere((variant) => variant.id == id);
    });
  }
  // =======================================================================
  
  Future<void> _saveForm() async {
    final isValid = _form.currentState!.validate();
    if (!isValid) return;

    _form.currentState!.save();
    
    _editedProduct = _editedProduct.copyWith(
      variants: _currentVariants,
      galleryImages: _galleryImages,
      specifications: _specifications,
    );

    setState(() => _isLoading = true);
    final productsProvider = Provider.of<ProductsProvider>(context, listen: false);

    try {
      if (_editedProduct.id.isNotEmpty) {
        await productsProvider.updateProduct(_editedProduct.id, _editedProduct);
      } else {
        await productsProvider.addProduct(_editedProduct);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Đã xảy ra lỗi!'),
            content: Text(error.toString()),
            actions: [TextButton(child: const Text('OK'), onPressed: () => Navigator.of(ctx).pop())],
          ),
        );
      }
    } 
    
    if (mounted) {
       setState(() => _isLoading = false);
    }
  }
  
  // Hàm kiểm tra URL
  String? _validateUrl(String? value) {
      if (value == null || value.isEmpty) {
        return 'Vui lòng nhập URL.';
      }
      if (Uri.tryParse(value)?.hasAbsolutePath != true) {
        return 'Vui lòng nhập URL hợp lệ.';
      }
      if (!value.startsWith('http://') && !value.startsWith('https://')) {
        return 'URL phải bắt đầu bằng http:// hoặc https://';
      }
      if (value.contains(RegExp(r'(?<!:)/{2,}'))) {
        return 'URL chứa dấu gạch chéo kép (//) không hợp lệ.';
      }
      return null;
  }


  Widget _buildGalleryManager(Color? cardColor) {
    return ExpansionTile(
      title: const Text('Gallery Ảnh', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      children: [
        Card(
          color: cardColor,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_galleryImages.isNotEmpty)
                  SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _galleryImages.length,
                      itemBuilder: (ctx, i) => Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: Stack(
                          alignment: Alignment.topRight,
                          children: [
                            Container(
                              width: 80, height: 80,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(
                                  image: NetworkImage(_galleryImages[i]), 
                                  fit: BoxFit.cover,
                                  // Thêm errorBuilder cho ảnh gallery
                                  onError: (exception, stackTrace) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () => setState(() => _galleryImages.removeAt(i)),
                              child: const CircleAvatar(radius: 12, backgroundColor: Colors.black54, child: Icon(Icons.close, color: Colors.white, size: 16)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _galleryImageController,
                        decoration: const InputDecoration(labelText: 'Thêm URL ảnh mới', hintText: 'https://...'),
                        keyboardType: TextInputType.url,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: Color(0xFF4CAF50)),
                      // +++ SỬA Ở ĐÂY: Thêm Validation cho Gallery +++
                      onPressed: () {
                        final newUrl = _galleryImageController.text.trim();
                        final validationError = _validateUrl(newUrl); // Gọi hàm kiểm tra

                        if (validationError == null) {
                          // Nếu URL hợp lệ
                          setState(() {
                            _galleryImages.add(newUrl);
                            _galleryImageController.clear();
                          });
                        } else {
                          // Nếu URL không hợp lệ
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Lỗi: $validationError'),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        }
                      },
                      // --- HẾT PHẦN SỬA ---
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildSpecificationsManager(Color? cardColor) {
    return ExpansionTile(
      title: const Text('Thông số kỹ thuật', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      children: [
        Card(
          color: cardColor,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if(_specifications.isNotEmpty)
                ..._specifications.entries.map((entry) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: Text(entry.value),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () => setState(() => _specifications.remove(entry.key)),
                    ),
                  )).toList(),
                Row(
                  children: [
                    Expanded(child: TextFormField(controller: _specKeyController, decoration: const InputDecoration(labelText: 'Thuộc tính'))),
                    const SizedBox(width: 10),
                    Expanded(child: TextFormField(controller: _specValueController, decoration: const InputDecoration(labelText: 'Giá trị'))),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: Color(0xFF4CAF50)),
                      onPressed: () {
                        if (_specKeyController.text.trim().isNotEmpty && _specValueController.text.trim().isNotEmpty) {
                          setState(() {
                            _specifications[_specKeyController.text.trim()] = _specValueController.text.trim();
                            _specKeyController.clear();
                            _specValueController.clear();
                          });
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Colors.grey[900] : Colors.white;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(_editedProduct.id.isEmpty ? 'Thêm Sản phẩm' : 'Sửa Sản phẩm'),
        actions: [
          IconButton(
            icon: _isLoading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3,)) 
                : const Icon(Icons.save),
            onPressed: _isLoading ? null : _saveForm,
          ),
        ],
      ),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        color: isDark ? Colors.black : const Color(0xFFF6F8FA),
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              children: [
                ExpansionTile(
                  initiallyExpanded: true,
                  title: const Text('Thông tin cơ bản', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  children: [
                    Card(
                      color: bgColor,
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            TextFormField(
                              initialValue: _initValues['title'],
                              decoration: const InputDecoration(labelText: 'Tên Sản phẩm'),
                              textInputAction: TextInputAction.next,
                              onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_priceFocusNode),
                              validator: (value) => (value == null || value.isEmpty) ? 'Vui lòng nhập tên.' : null,
                              onSaved: (value) => _editedProduct = _editedProduct.copyWith(title: value!),
                            ),
                            TextFormField(
                              initialValue: _initValues['price'],
                              decoration: const InputDecoration(labelText: 'Giá bán (₫)'),
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              focusNode: _priceFocusNode,
                              validator: (value) {
                                if (value == null || value.isEmpty) return 'Vui lòng nhập giá.';
                                if (double.tryParse(value) == null) return 'Vui lòng nhập số hợp lệ.';
                                if (double.parse(value) <= 0) return 'Giá phải lớn hơn 0.';
                                return null;
                              },
                              onSaved: (value) => _editedProduct = _editedProduct.copyWith(price: double.parse(value!)),
                            ),
                            
                            TextFormField(
                              controller: _originalPriceController,
                              decoration: const InputDecoration(labelText: 'Giá gốc (nếu có) (₫)'),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value != null && value.isNotEmpty && double.tryParse(value) == null) {
                                  return 'Vui lòng nhập số hợp lệ.';
                                }
                                return null;
                              },
                              onSaved: (value) {
                                _editedProduct = _editedProduct.copyWith(
                                  originalPrice: (value == null || value.isEmpty) ? null : double.tryParse(value),
                                );
                              },
                            ),
                            TextFormField(
                              controller: _soldCountController,
                              decoration: const InputDecoration(labelText: 'Số lượng đã bán'),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                 if (value != null && value.isNotEmpty && int.tryParse(value) == null) {
                                   return 'Vui lòng nhập số nguyên hợp lệ.';
                                 }
                                 return null;
                              },
                              onSaved: (value) {
                                _editedProduct = _editedProduct.copyWith(
                                  soldCount: (value == null || value.isEmpty) ? 0 : int.tryParse(value),
                                );
                              },
                            ),
                            
                            TextFormField(
                              initialValue: _initValues['description'],
                              decoration: const InputDecoration(labelText: 'Mô tả'),
                              maxLines: 3,
                              keyboardType: TextInputType.multiline,
                              focusNode: _descriptionFocusNode,
                              validator: (value) => (value == null || value.isEmpty) ? 'Vui lòng nhập mô tả.' : null,
                              onSaved: (value) => _editedProduct = _editedProduct.copyWith(description: value!),
                            ),
                            const SizedBox(height: 10),
                            Row(
                               crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  width: 100,
                                  height: 100,
                                  margin: const EdgeInsets.only(top: 8, right: 10),
                                  decoration: BoxDecoration(
                                    border: Border.all(width: 1, color: Colors.grey),
                                    borderRadius: BorderRadius.circular(8)
                                  ),
                                  child: _imageUrlController.text.isEmpty
                                    ? const Center(child: Text('Nhập URL'))
                                    : ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(_imageUrlController.text, fit: BoxFit.cover, errorBuilder: (ctx, err, st) => const Center(child: Text('Lỗi ảnh'),),),
                                    )
                                ),
                                Expanded(
                                  child: TextFormField(
                                    decoration: const InputDecoration(labelText: 'Image URL'),
                                    keyboardType: TextInputType.url,
                                    textInputAction: TextInputAction.done,
                                    controller: _imageUrlController,
                                    focusNode: _imageUrlFocusNode,
                                    onFieldSubmitted: (_) => _saveForm(),
                                    
                                    // +++ SỬA VALIDATOR Ở ĐÂY +++
                                    // Gọi hàm kiểm tra chung
                                    validator: _validateUrl,
                                    // --- HẾT PHẦN SỬA ---
                                    
                                    onSaved: (value) => _editedProduct = _editedProduct.copyWith(imageUrl: value!),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 10),
                _buildGalleryManager(bgColor),
                
                const SizedBox(height: 10),
                _buildSpecificationsManager(bgColor),
                
                const SizedBox(height: 10),
                
                ExpansionTile(
                  initiallyExpanded: true,
                  title: const Text('Biến thể & Tồn kho', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  children: [
                    Card(
                      color: bgColor,
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                           children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Quản lý biến thể', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                IconButton(
                                  icon: const Icon(Icons.add_circle, color: Color(0xFF4CAF50)),
                                  onPressed: () => _openVariantDialog(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (_currentVariants.isEmpty)
                                const Padding( padding: EdgeInsets.all(8.0), child: Text('Chưa có biến thể nào.'), )
                            else
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _currentVariants.length,
                                itemBuilder: (_, i) {
                                  final variant = _currentVariants[i];
                                  return ListTile(
                                    title: Text(variant.name),
                                    subtitle: Text(
                                      'Tồn kho: ${variant.stock}',
                                      style: TextStyle(color: variant.stock == 0 ? Colors.red : Colors.green),
                                    ),
                                    trailing: SizedBox(
                                      width: 96,
                                      child: Row(
                                        children: [
                                          IconButton(icon: const Icon(Icons.edit, color: Colors.blueGrey), onPressed: () => _openVariantDialog(variant)),
                                          IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => _deleteVariant(variant.id)),
                                        ],
                                      ),
                                    ),
                                  );
                                }
                              ),
                           ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}