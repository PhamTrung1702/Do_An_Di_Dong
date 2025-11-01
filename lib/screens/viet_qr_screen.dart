// lib/screens/viet_qr_screen.dart

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart'; // Sử dụng QrImageView để tạo QR thô
import '../utils/app_constants.dart';
import 'package:flutter/services.dart'; // Để dùng Clipboard

class VietQrScreen extends StatelessWidget {
  
  final String orderId;
  final double finalAmount;

  const VietQrScreen({
    super.key,
    required this.orderId,
    required this.finalAmount,
  });

  // +++ THÔNG TIN NGÂN HÀNG CỦA BẠN (TECHCOMBANK) +++
  final String _bankBin = "970407"; // Mã BIN 6 số của Techcombank
  final String _accountNo = "170208052004"; // Số tài khoản của bạn
  final String _accountName = "PHAM THANH TRUNG"; // Tên của bạn
  final String _bankName = "Techcombank"; // Tên ngân hàng
  // ---

  // Hàm copy vào clipboard
  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã sao chép nội dung!'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    // Tạo nội dung chuyển khoản (Giống ảnh 1: "TT -[orderId]")
    final String paymentContent = "TT -${orderId}";
    
    // Tạo chuỗi dữ liệu chuẩn VietQR để tạo QR thô
    final String qrData = 'https://qr.vietqr.io/$_bankBin/$_accountNo/${finalAmount.toInt()}?addInfo=${Uri.encodeComponent(paymentContent)}&accountName=${Uri.encodeComponent(_accountName)}';


    return Scaffold(
      appBar: AppBar(
        title: const Text('Thanh toán VietQR'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Bố cục giống ảnh cũ
              Card(
                // Thẻ này sẽ tự động dùng màu dark mode
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Vui lòng quét mã QR để thanh toán',
                        style: TextStyle(
                          fontSize: 18, 
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      // Mã QR thô (giống ảnh 1)
                      Container(
                        width: 250, 
                        height: 250, 
                        decoration: BoxDecoration(
                          color: Colors.white, // Nền QR luôn phải là màu trắng
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.all(16), // Padding cho QR
                        child: QrImageView(
                          data: qrData,
                          version: QrVersions.auto,
                          size: 200.0, 
                          gapless: true,
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black, // Màu QR là màu đen
                          errorStateBuilder: (cxt, err) {
                            return const Center(
                              child: Text(
                                "Không thể tạo mã QR.",
                                textAlign: TextAlign.center,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Thông tin chi tiết (giống ảnh 1)
                      _buildDetailRow(
                        context,
                        'Số tiền:', 
                        AppConstants.formatCurrency(finalAmount), 
                        isDarkMode, 
                        isAmount: true,
                        canCopy: true,
                      ),
                      _buildDetailRow(context, 'Nội dung CK:', paymentContent, isDarkMode, canCopy: true),
                      _buildDetailRow(context, 'STK:', _accountNo, isDarkMode, canCopy: true),
                      _buildDetailRow(context, 'Tên NH:', _bankName, isDarkMode),
                      _buildDetailRow(context, 'Người nhận:', _accountName, isDarkMode),
                      
                      const SizedBox(height: 20),
                      Text(
                        'Lưu ý: Vui lòng đảm bảo nhập đúng nội dung chuyển khoản để đơn hàng được xác nhận tự động.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13, 
                          fontStyle: FontStyle.italic, 
                          color: isDarkMode ? Colors.grey[400] : Colors.grey[600]
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Nút "Đã thanh toán xong" (giống ảnh 2)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  child: const Text('Đã thanh toán xong'),
                  onPressed: () {
                    // Đưa người dùng về trang chủ
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      '/', (route) => false,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget helper để tạo 1 hàng thông tin (giống ảnh 1)
  Widget _buildDetailRow(BuildContext context, String label, String value, bool isDarkMode, {bool isAmount = false, bool canCopy = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: isDarkMode ? Colors.white70 : Colors.black54,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: isAmount ? 18 : 16, 
                fontWeight: isAmount ? FontWeight.bold : FontWeight.w600,
                color: isAmount 
                  ? AppConstants.primaryColor 
                  : (isDarkMode ? Colors.white : Colors.black),
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          // Thêm nút copy
          if (canCopy)
            IconButton(
              icon: Icon(Icons.copy, size: 18, color: theme.colorScheme.primary.withOpacity(0.7)),
              padding: const EdgeInsets.only(left: 10, top: 0, bottom: 0),
              constraints: const BoxConstraints(),
              onPressed: () => _copyToClipboard(context, value),
            )
          else 
            const SizedBox(width: 48), // Giữ khoảng cách
        ],
      ),
    );
  }
}