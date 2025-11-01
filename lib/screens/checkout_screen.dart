// lib/screens/checkout_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/auth_provider.dart'; // <-- Import
import '../models/address_model.dart';      // <-- Import
import '../models/card_model.dart';      // <-- Import
import './address_book_screen.dart';       // <-- Import
import './edit_card_screen.dart'; // <-- Import
import './order_success_screen.dart';
import '../utils/app_constants.dart';
import './viet_qr_screen.dart'; 


class CheckoutScreen extends StatelessWidget {
  static const routeName = '/checkout';

  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (cart.itemCount == 0) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'Thanh toán',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: const Center(
          child: Text('Giỏ hàng trống! Vui lòng quay lại mua sắm.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor:
          isDarkMode ? const Color(0xFF0D1B2A) : const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Thanh toán & Đặt hàng',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: isDarkMode ? Colors.amberAccent : const Color(0xFF1B263B),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        iconTheme: IconThemeData(
          color: isDarkMode ? Colors.amberAccent : const Color(0xFF1B263B),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: OrderForm(cart: cart),
      ),
    );
  }
}

class OrderForm extends StatefulWidget {
  final CartProvider cart;
  const OrderForm({super.key, required this.cart});

  @override
  State<OrderForm> createState() => _OrderFormState();
}

class _OrderFormState extends State<OrderForm> {
  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  String? _selectedPaymentMethod = 'COD';

  // State cho Địa chỉ
  bool _isLoadingAddress = true; 
  
  // State cho Thẻ
  bool _isLoadingCards = true;
  List<CardModel> _savedCards = [];
  String? _selectedCardId;

  @override
  void initState() {
    super.initState();
    _addressController.addListener(() => setState(() {}));
    _fetchInitialData(); 
  }

  // Gộp 2 hàm fetch
  Future<void> _fetchInitialData() async {
    // Tải đồng thời cả hai
    await Future.wait([
      _fetchAndSetDefaultAddress(),
      _fetchSavedCards()
    ]);
  }

  Future<void> _fetchAndSetDefaultAddress() async {
    setState(() => _isLoadingAddress = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    try {
      if (authProvider.addresses.isEmpty) {
        await authProvider.fetchAddresses();
      }
      final addresses = authProvider.addresses;
      Address? defaultAddress;
      try {
        defaultAddress = addresses.firstWhere((addr) => addr.isDefault);
      } catch (e) {
        defaultAddress = addresses.isNotEmpty ? addresses.first : null;
      }

      if (mounted && defaultAddress != null) {
        setState(() {
          _addressController.text = defaultAddress!.streetAddress;
        });
      }
    } catch (e) {
      debugPrint("Lỗi tải địa chỉ: $e");
    }
    if (mounted) {
      setState(() => _isLoadingAddress = false);
    }
  }

  Future<void> _fetchSavedCards() async {
    setState(() => _isLoadingCards = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    try {
      if (authProvider.cards.isEmpty) {
        await authProvider.fetchCards();
      }
      if (mounted) {
        setState(() {
          _savedCards = authProvider.cards;
          if (_savedCards.isNotEmpty) {
            _selectedCardId = _savedCards.first.id;
          }
          _isLoadingCards = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingCards = false);
      }
      debugPrint('Lỗi tải thẻ: $e');
    }
  }

  Future<void> _selectAddressFromBook() async {
    final selectedAddress = await Navigator.of(context).pushNamed(
      AddressBookScreen.routeName,
      arguments: true, 
    );
    if (selectedAddress != null && selectedAddress is Address && mounted) {
      setState(() {
        _addressController.text = selectedAddress.streetAddress;
      });
    }
  }

  Future<void> _navigateAndAddNewCard() async {
    await Navigator.of(context).pushNamed(EditCardScreen.routeName);
    // Khi quay lại, tải lại danh sách thẻ
    _fetchSavedCards();
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final cart = widget.cart;
    final finalTotal = cart.totalAmount + AppConstants.shippingFee;

    // Cập nhật logic `canOrder`
    final bool cardPaymentValid = _selectedPaymentMethod == 'Card' ? _selectedCardId != null : true;
    final bool canOrder = cart.totalAmount > 0 &&
        !_isLoading &&
        _addressController.text.trim().length >= AppConstants.minAddressLength &&
        _selectedPaymentMethod != null &&
        cardPaymentValid; 

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode
            ? const Color(0xFF1B263B).withOpacity(0.95)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withOpacity(0.4)
                : Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAddressField(isDarkMode),
            const SizedBox(height: 16),
            _buildPaymentSection(isDarkMode),

            // +++ PHẦN BỊ THIẾU Ở LẦN TRƯỚC LÀ ĐÂY +++
            // Hiển thị mục chọn thẻ nếu 'Card' được chọn
            if (_selectedPaymentMethod == 'Card')
              _buildCardSelectionSection(isDarkMode),
            // --- HẾT PHẦN SỬA ---

            const SizedBox(height: 16),
            _buildOrderSummary(cart, finalTotal, isDarkMode),
            const SizedBox(height: 20),
            _buildOrderButton(context, canOrder, finalTotal, isDarkMode),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressField(bool isDarkMode) {
     return TextFormField(
      controller: _addressController,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '⚠️ Vui lòng nhập địa chỉ giao hàng';
        }
        if (value.trim().length < AppConstants.minAddressLength) {
          return '⚠️ Địa chỉ quá ngắn (tối thiểu ${AppConstants.minAddressLength} ký tự)';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: 'Địa chỉ giao hàng *',
        labelStyle: TextStyle(
            color: isDarkMode ? Colors.white70 : Colors.black54,
            fontWeight: FontWeight.w500),
        hintText: 'VD: 123 Lê Lợi, Q.1, TP.HCM',
        prefixIcon:
            const Icon(Icons.location_on_outlined, color: AppConstants.primaryColor),
        suffixIcon: _isLoadingAddress 
          ? const Padding(
              padding: EdgeInsets.all(12.0),
              child: SizedBox(
                width: 20, 
                height: 20, 
                child: CircularProgressIndicator(strokeWidth: 2)),
            )
          : IconButton(
              icon: const Icon(Icons.contact_page_outlined, color: AppConstants.primaryColor),
              tooltip: 'Chọn từ sổ địa chỉ',
              onPressed: _selectAddressFromBook,
            ),
        filled: true,
        fillColor: isDarkMode
            ? Colors.white.withOpacity(0.05)
            : Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        counterText:
            '${_addressController.text.length}/${AppConstants.minAddressLength}+',
      ),
      maxLines: 2,
      style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
    );
  }

  Widget _buildPaymentSection(bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Phương thức Thanh toán *',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        _buildPaymentOption('COD', 'Thanh toán khi nhận hàng (COD)', Icons.delivery_dining),
        _buildPaymentOption('Card', 'Thẻ Tín dụng/Ghi nợ', Icons.credit_card),
        _buildPaymentOption('VietQR', 'Chuyển khoản / VietQR', Icons.qr_code_2_outlined),
      ],
    );
  }

  Widget _buildPaymentOption(String value, String title, IconData icon) {
    return RadioListTile<String>(
      title: Row(
        children: [
          Icon(icon, size: 20, color: AppConstants.primaryColor),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 14))),
        ],
      ),
      value: value,
      groupValue: _selectedPaymentMethod,
      onChanged: (String? newValue) {
        setState(() {
          _selectedPaymentMethod = newValue;
          if (newValue != 'Card') {
            _selectedCardId = null; 
          } else if (_savedCards.isNotEmpty) {
            _selectedCardId = _savedCards.first.id; 
          }
        });
      },
      contentPadding: EdgeInsets.zero,
      dense: true,
      activeColor: AppConstants.primaryColor,
    );
  }

  // Widget hiển thị danh sách thẻ
  Widget _buildCardSelectionSection(bool isDarkMode) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 8.0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.white.withOpacity(0.05) : theme.inputDecorationTheme.fillColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDarkMode ? Colors.white24 : Colors.grey.shade300),
      ),
      child: _isLoadingCards
          ? const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()))
          : _savedCards.isEmpty
              ? Center( 
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      children: [
                        Text("Bạn chưa lưu thẻ nào.", style: TextStyle(color: Colors.grey[600])),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text("Thêm thẻ mới"),
                          onPressed: _navigateAndAddNewCard,
                          style: OutlinedButton.styleFrom(
                             side: BorderSide(color: theme.colorScheme.primary),
                          ),
                        )
                      ],
                    ),
                  ),
                )
              : Column( 
                  children: [
                    ..._savedCards.map((card) {
                      return RadioListTile<String>(
                        value: card.id,
                        groupValue: _selectedCardId,
                        onChanged: (id) => setState(() => _selectedCardId = id),
                        title: Text('**** **** **** ${card.last4Digits}'),
                        subtitle: Text('${card.cardBrand} - ${card.cardHolderName}'),
                        secondary: Icon(
                          card.cardBrand == 'Visa' ? Icons.credit_card : Icons.credit_card_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        activeColor: theme.colorScheme.primary,
                      );
                    }).toList(),
                    const Divider(),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      label: const Text("Thêm một thẻ khác"),
                      onPressed: _navigateAndAddNewCard,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: theme.colorScheme.primary),
                      ),
                    )
                  ],
                ),
    );
  }

  Widget _buildOrderSummary(CartProvider cart, double finalTotal, bool isDarkMode) {
     return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tóm tắt đơn hàng',
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black),
        ),
        const SizedBox(height: 8),
        _buildSummaryRow('Tổng tiền hàng:', AppConstants.formatCurrency(cart.totalAmount), isDarkMode),
        _buildSummaryRow('Phí vận chuyển:', AppConstants.formatCurrency(AppConstants.shippingFee), isDarkMode),
        const Divider(thickness: 1),
        _buildSummaryRow('Tổng cộng:', AppConstants.formatCurrency(finalTotal), isDarkMode, isTotal: true),
      ],
    );
  }

  Widget _buildSummaryRow(String title, String value, bool isDarkMode, {bool isTotal = false}) {
      return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: TextStyle(
                fontSize: isTotal ? 16 : 14,
                color: isDarkMode ? Colors.white70 : Colors.grey[800],
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              )),
          Text(value,
              style: TextStyle(
                fontSize: isTotal ? 16 : 14,
                color: isTotal ? AppConstants.primaryColor : (isDarkMode ? Colors.white : Colors.black),
                fontWeight: FontWeight.bold,
              )),
        ],
      ),
    );
  }

  Widget _buildOrderButton(BuildContext context, bool canOrder, double finalTotal, bool isDarkMode) {
    String buttonText = 'ĐẶT HÀNG NGAY';
    VoidCallback? onPressedAction = canOrder ? () => _showConfirmationDialog(context, finalTotal) : null;

    if (_selectedPaymentMethod == 'VietQR') {
        buttonText = 'TẠO MÃ THANH TOÁN';
        onPressedAction = canOrder ? () => _placeOrder(context, finalTotal) : null;
    }

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressedAction, 
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.primaryColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade400,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
              )
            : Text(buttonText,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Future<void> _showConfirmationDialog(BuildContext context, double finalTotal) async {
     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    String paymentMethodName = _selectedPaymentMethod ?? '';
    if (paymentMethodName == 'COD') paymentMethodName = 'COD (Tiền mặt)';
    if (paymentMethodName == 'Card') {
      final selectedCard = _savedCards.firstWhere((c) => c.id == _selectedCardId, 
          orElse: () => CardModel(id: '', cardHolderName: 'N/A', cardNumber: '0000', expiryDate: ''));
      paymentMethodName = 'Thẻ (**** ${selectedCard.last4Digits})';
    }
    if (paymentMethodName == 'VietQR') paymentMethodName = 'Chuyển khoản / VietQR';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDarkMode
            ? const Color(0xFF1B263B)
            : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.info_outline, color: AppConstants.primaryColor),
            SizedBox(width: 8),
            Text('Xác nhận đơn hàng'),
          ],
        ),
        content: Text(
          '📍 Địa chỉ: ${_addressController.text}\n'
          '💳 Thanh toán: $paymentMethodName\n' 
          '💰 Tổng: ${AppConstants.formatCurrency(finalTotal)}',
          style: TextStyle(
            color: isDarkMode ? Colors.white70 : Colors.black87,
            fontSize: 15,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted && 
        _selectedPaymentMethod != 'VietQR') {
      await _placeOrder(context, finalTotal);
    }
  }

  Future<void> _placeOrder(BuildContext context, double finalTotal) async {
    if (!_formKey.currentState!.validate()) return;

    final address = _addressController.text.trim();
    final currentPaymentMethod = _selectedPaymentMethod!;
    final ordersProvider = Provider.of<OrdersProvider>(context, listen: false);

    setState(() => _isLoading = true);

    try {
      final newOrderId = await ordersProvider.addOrder(
        widget.cart.items.values.toList(),
        finalTotal,
        address,
        currentPaymentMethod,
        // Gửi ID thẻ nếu phương thức là 'Card'
        currentPaymentMethod == 'Card' ? _selectedCardId : null,
      );

      widget.cart.clear(); 

      if (mounted) {
        if (currentPaymentMethod == 'VietQR') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (ctx) => VietQrScreen(
                orderId: newOrderId, 
                finalAmount: finalTotal,
              ),
            ),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (ctx) => OrderSuccessScreen(
                orderId: newOrderId,
                finalAmount: finalTotal,
                paymentMethod: currentPaymentMethod,
              ),
            ),
          );
        }
      }

    } catch (error) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('Lỗi: ${error.toString()}')),
              ],
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }
}