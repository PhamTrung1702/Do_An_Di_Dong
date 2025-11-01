// lib/widgets/bank_info_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BankInfoWidget extends StatelessWidget {
  const BankInfoWidget({super.key});

  // Hàm để hiển thị thông báo "Đã sao chép"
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

  // Widget hiển thị một hàng thông tin kèm nút sao chép
  Widget _buildInfoRow(
      BuildContext context, String label, String value, IconData icon) {
    // Lấy màu từ theme
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final onSurfaceColor = theme.colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  // +++ 1. SỬA MÀU CHỮ +++
                  style: TextStyle(
                      fontSize: 12, color: onSurfaceColor.withOpacity(0.6)),
                ),
                Text(
                  value,
                  // +++ 2. SỬA MÀU CHỮ +++
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: onSurfaceColor.withOpacity(0.9)),
                ),
              ],
            ),
          ),
          IconButton(
            // +++ 3. SỬA MÀU ICON +++
            icon: Icon(icon, color: primaryColor, size: 20),
            onPressed: () => _copyToClipboard(context, value),
            tooltip: 'Sao chép',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        // +++ 4. SỬA MÀU NỀN +++
        // Sử dụng màu fill từ input theme (hoặc màu surface sáng hơn)
        color: theme.inputDecorationTheme.fillColor ?? theme.colorScheme.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Thông tin chuyển khoản',
            // +++ 5. SỬA MÀU CHỮ +++
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary),
          ),
          const Divider(),
          _buildInfoRow(
              context, 'Tên Ngân hàng', 'Ngân hàng ABC', Icons.account_balance),
          _buildInfoRow(
              context, 'Số tài khoản', '1234 5678 9012 3456', Icons.credit_card),
          _buildInfoRow(
              context, 'Tên chủ tài khoản', 'CÔNG TY TNHH THƯƠG MẠI XYZ',
              Icons.person_outline),
          _buildInfoRow(
              context, 'Nội dung chuyển khoản (Bắt buộc)', '[SỐ ĐIỆN THOẠI CỦA BẠN]',
              Icons.phone_android),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Lưu ý: Vui lòng ghi SỐ ĐIỆN THOẠI đặt hàng của bạn vào nội dung CK. Đơn hàng sẽ được xử lý sau khi chúng tôi xác nhận giao dịch.',
              // +++ 6. SỬA MÀU CHỮ +++
              style: TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }
}