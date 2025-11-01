// lib/screens/admin_reports_screen.dart

import 'package:flutter/material.dart'; // <-- LỖI LÀ DO THIẾU DÒNG NÀY
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart'; 
import 'package:intl/intl.dart';

import '../providers/orders_provider.dart';
import '../providers/products_provider.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../utils/app_constants.dart';

// Lớp helper để giữ dữ liệu thống kê
class _ReportData {
  final double totalRevenue;
  final int totalOrders;
  final List<_ProductSale> topProducts;
  final Map<int, double> weeklyRevenue; // <Ngày trong tuần, Doanh thu>

  _ReportData({
    required this.totalRevenue,
    required this.totalOrders,
    required this.topProducts,
    required this.weeklyRevenue,
  });
}

// Lớp helper cho sản phẩm bán chạy
class _ProductSale {
  final String title;
  final int quantity;
  _ProductSale(this.title, this.quantity);
}

class AdminReportsScreen extends StatelessWidget {
  static const routeName = '/admin-reports';

  const AdminReportsScreen({super.key});

  // Hàm xử lý logic thống kê
  Future<_ReportData> _generateReport(BuildContext context) async {
    final ordersProvider = Provider.of<OrdersProvider>(context, listen: false);
    final productsProvider = Provider.of<ProductsProvider>(context, listen: false);

    // 1. Tải tất cả đơn hàng và sản phẩm
    // (Chúng ta cần productsProvider để lấy tên sản phẩm từ ID)
    await productsProvider.fetchProducts(false); // Tải tất cả sản phẩm
    final List<OrderModel> allOrders = await ordersProvider.fetchAllOrders();
    final List<ProductModel> allProducts = productsProvider.allItems;

    // Biến tạm để xử lý
    double totalRevenue = 0.0;
    final Map<String, int> productSales = {}; // Map<ProductId, Quantity>
    final Map<int, double> weeklyRevenue = { // 1=Thứ 2, ..., 7=Chủ Nhật (DateTime.weekday)
      1: 0.0, 2: 0.0, 3: 0.0, 4: 0.0, 5: 0.0, 6: 0.0, 7: 0.0,
    };
    final now = DateTime.now();
    final last7Days = now.subtract(const Duration(days: 7));

    // 2. Lặp qua tất cả đơn hàng để tổng hợp
    for (var order in allOrders) {
      // Chỉ tính doanh thu cho đơn "Đã giao hàng"
      if (order.status == 'Đã giao hàng') {
        totalRevenue += order.amount;

        // Tính doanh thu 7 ngày qua
        if (order.dateTime.isAfter(last7Days)) {
          final dayOfWeek = order.dateTime.weekday; // 1=Thứ 2, 7=Chủ Nhật
          weeklyRevenue[dayOfWeek] = (weeklyRevenue[dayOfWeek] ?? 0.0) + order.amount;
        }
      }

      // Đếm sản phẩm bán chạy (từ tất cả các đơn, kể cả đơn chưa giao)
      for (var prod in order.products) {
        productSales[prod.productId] = (productSales[prod.productId] ?? 0) + prod.quantity;
      }
    }

    // 3. Xử lý Top sản phẩm bán chạy
    final List<_ProductSale> topProducts = productSales.entries
        .map((entry) {
          String title = "Sản phẩm không xác định";
          try {
            // Lấy tên sản phẩm từ ID
            title = allProducts.firstWhere((p) => p.id == entry.key).title;
          } catch (e) { /* Bỏ qua nếu không tìm thấy */ }
          return _ProductSale(title, entry.value);
        })
        .toList();
    
    // Sắp xếp giảm dần theo số lượng
    topProducts.sort((a, b) => b.quantity.compareTo(a.quantity));

    return _ReportData(
      totalRevenue: totalRevenue,
      totalOrders: allOrders.length,
      topProducts: topProducts.take(5).toList(), // Lấy 5 sản phẩm đầu
      weeklyRevenue: weeklyRevenue,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Báo cáo thống kê'),
      ),
      // Dùng FutureBuilder để tải và xử lý dữ liệu
      body: FutureBuilder(
        future: _generateReport(context),
        builder: (ctx, snapshot) {
          // Trạng thái Đang tải...
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Trạng thái Lỗi
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Lỗi tải báo cáo: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          // Trạng thái Thành công
          final report = snapshot.data as _ReportData;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 2 Thẻ thông tin chính (KBI)
                Row(
                  children: [
                    Expanded(
                      child: _buildKpiCard(
                        context,
                        title: 'Tổng doanh thu',
                        value: AppConstants.formatCurrency(report.totalRevenue),
                        icon: Icons.monetization_on,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildKpiCard(
                        context,
                        title: 'Tổng đơn hàng',
                        value: report.totalOrders.toString(),
                        icon: Icons.receipt_long,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Biểu đồ doanh thu 7 ngày
                _buildRevenueChartCard(context, report.weeklyRevenue),
                
                const SizedBox(height: 24),

                // Top sản phẩm bán chạy
                _buildTopSellingCard(context, report.topProducts),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- CÁC WIDGET HELPER ĐỂ VẼ GIAO DIỆN ---

  // Widget cho Thẻ KBI (Tổng doanh thu, Tổng đơn hàng)
  Widget _buildKpiCard(BuildContext context, {required String title, required String value, required IconData icon, required Color color}) {
    final theme = Theme.of(context);
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                    fontSize: 15,
                  ),
                ),
                Icon(icon, color: color),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget cho Card Top sản phẩm
  Widget _buildTopSellingCard(BuildContext context, List<_ProductSale> topProducts) {
    final theme = Theme.of(context);
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top 5 Sản phẩm Bán chạy',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            if (topProducts.isEmpty)
              const Text('Chưa có dữ liệu bán hàng.')
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: topProducts.length,
                itemBuilder: (ctx, index) {
                  final prod = topProducts[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        Text(
                          '${index + 1}.',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            prod.title,
                            style: const TextStyle(fontSize: 15),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${prod.quantity} đã bán',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  // Widget cho Biểu đồ Doanh thu
  Widget _buildRevenueChartCard(BuildContext context, Map<int, double> weeklyRevenue) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    // Tạo dữ liệu cho các cột
    final List<BarChartGroupData> barGroups = weeklyRevenue.entries.map((entry) {
      return BarChartGroupData(
        x: entry.key, // 1 = T2, 7 = CN
        barRods: [
          BarChartRodData(
            toY: entry.value,
            color: theme.colorScheme.primary,
            width: 16,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
          ),
        ],
      );
    }).toList();

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Doanh thu 7 ngày qua (Đã giao)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  barGroups: barGroups,
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 50000000), // Chia lưới ngang
                  titlesData: FlTitlesData(
                    show: true,
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 60, // Thêm không gian cho số tiền
                        getTitlesWidget: (value, meta) {
                          if (value == 0) return const Text('');
                          // Hiển thị dạng triệu (vd: 350M)
                          final formatter = NumberFormat.compact(locale: 'vi_VN');
                          return Text(formatter.format(value), style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54, fontSize: 10));
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          String text;
                          switch (value.toInt()) {
                            case 1: text = 'T2'; break;
                            case 2: text = 'T3'; break;
                            case 3: text = 'T4'; break;
                            case 4: text = 'T5'; break;
                            case 5: text = 'T6'; break;
                            case 6: text = 'T7'; break;
                            case 7: text = 'CN'; break;
                            default: text = '';
                          }
                          return Text(text, style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54, fontSize: 12, fontWeight: FontWeight.w600));
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}