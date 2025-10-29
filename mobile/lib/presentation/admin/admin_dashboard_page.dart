import 'package:flutter/material.dart';
import '../../data/repositories/api_repository.dart';
import '../../core/utils/format_utils.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final repo = ApiRepository();
  bool loading = true;

  List<Map<String, dynamic>> revenues = [];
  List<Map<String, dynamic>> topCats = [];
  List<Map<String, dynamic>> logs = [];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => loading = true);
    try {
      final rev = await repo.getRevenueReport();
      final cat = await repo.getTopCategoryReport();
      final log = await repo.getOrderLogReport();
      setState(() {
        revenues = rev;
        topCats = cat;
        logs = log;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Lỗi tải báo cáo: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📊 Bảng điều khiển quản trị'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReports,
            tooltip: 'Tải lại dữ liệu',
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadReports,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRevenueCard(),
              const SizedBox(height: 24),
              _buildTopCategoryCard(),
              const SizedBox(height: 24),
              _buildOrderLogCard(),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // 💰 Doanh thu hôm nay
  // ==========================================================
  Widget _buildRevenueCard() {
    final total = revenues.isNotEmpty
        ? revenues.fold<double>(
        0, (sum, e) => sum + (e['TongDoanhThu'] ?? e['totalRevenue'] ?? 0))
        : 0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Icon(Icons.attach_money, size: 40, color: Colors.green),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tổng doanh thu hôm nay',
                      style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  Text(FormatUtils.currency(total),
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.green)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // 🏆 Loại món bán chạy
  // ==========================================================
  Widget _buildTopCategoryCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('🏆 Loại món bán chạy',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            if (topCats.isEmpty)
              const Text('Chưa có dữ liệu',
                  style: TextStyle(color: Colors.grey))
            else
              ...topCats.map((c) {
                return ListTile(
                  leading: const Icon(Icons.local_cafe, color: Colors.orange),
                  title: Text(c['TenLoaiMon'] ?? c['category_name'] ?? ''),
                  trailing: Text(
                    '${c['TongSoLuongBan'] ?? c['totalSold'] ?? 0} ly',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // 🧾 Nhật ký Order gần đây
  // ==========================================================
  Widget _buildOrderLogCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('🧾 Nhật ký đơn hàng gần đây',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            if (logs.isEmpty)
              const Text('Không có nhật ký đơn hàng',
                  style: TextStyle(color: Colors.grey))
            else
              Column(
                children: logs.take(10).map((log) {
                  return ListTile(
                    leading: const Icon(Icons.receipt_long,
                        color: Colors.blueGrey),
                    title: Text('Order #${log['OrderId'] ?? log['order_id']}'),
                    subtitle: Text(
                        '${log['NguoiTao'] ?? log['createdBy']} - ${log['TrangThai'] ?? log['status'] ?? ''}'),
                    trailing: Text(
                      FormatUtils.shortDate(
                          log['ThoiGianOrder'] ?? log['createdAt']),
                      style: const TextStyle(color: Colors.grey),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
