import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database_helper.dart';
import '../models.dart';
import 'login_screen.dart';

class UserScreen extends StatefulWidget {
  final User user;
  const UserScreen({super.key, required this.user});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  int _currentIndex = 0;
  final _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _hairstyles = [];
  List<Map<String, dynamic>> _history = [];
  List<Map<String, dynamic>> _barbers = []; // ← THÊM MỚI: danh sách thợ

  final formatCurrency = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final styles = await _dbHelper.getHairstyles();
    final hist = await _dbHelper.getUserHistory(widget.user.id!);
    final barbers = await _dbHelper.getBarbers();

    if (!mounted) return;
    setState(() {
      _hairstyles = styles;
      _history = hist;
      _barbers = barbers;
    });
  }

  // =========================================================================
  // HÀM ĐẶT LỊCH HOÀN CHỈNH (Chọn thợ → Chọn ngày giờ → Lưu)
  // =========================================================================
  void _showBookingDialog(int styleId, String styleName) {
    int? selectedBarberId;
    String? selectedDateString;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                'Đặt lịch • $styleName',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.brown),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // CHỌN THỢ CẮT TÓC (BẮT BUỘC)
                    DropdownButtonFormField<int>(
                      isExpanded: true, // ← ĐÃ FIX: Thêm isExpanded để tránh lỗi sọc vàng đen
                      value: selectedBarberId,
                      decoration: const InputDecoration(
                        labelText: 'Chọn thợ cắt tóc *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      items: _barbers.map((barber) {
                        return DropdownMenuItem<int>(
                          value: barber['id'],
                          child: Text(
                            '${barber['name']} - ${barber['specialty']}',
                            overflow: TextOverflow.ellipsis, // ← ĐÃ FIX: Thêm ellipsis để thu gọn chữ dài thành "..."
                          ),
                        );
                      }).toList(),
                      onChanged: (value) => setDialogState(() => selectedBarberId = value),
                      hint: const Text('Chọn thợ...'),
                    ),
                    const SizedBox(height: 20),

                    // CHỌN NGÀY & GIỜ
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 30)),
                        );
                        if (date == null || !context.mounted) return;

                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (time == null) return;

                        final dateTime = DateTime(
                          date.year,
                          date.month,
                          date.day,
                          time.hour,
                          time.minute,
                        );

                        setDialogState(() {
                          selectedDateString = DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
                        });
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Ngày & giờ *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          selectedDateString ?? 'Chọn ngày giờ...',
                          style: TextStyle(
                            color: selectedDateString == null ? Colors.grey : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (selectedBarberId == null || selectedDateString == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Vui lòng chọn thợ và ngày giờ!'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      return;
                    }

                    // TẠO LỊCH HẸN VỚI barberId
                    final appointment = Appointment(
                      userId: widget.user.id!,
                      hairstyleId: styleId,
                      barberId: selectedBarberId!, // ← ĐÃ FIX LỖI barberId required
                      dateTime: selectedDateString!,
                    );

                    await _dbHelper.bookAppointment(appointment);

                    if (!mounted) return;
                    Navigator.pop(context); // Đóng dialog

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Đã đặt lịch $styleName với thợ ${_barbers.firstWhere((b) => b['id'] == selectedBarberId)['name']}'),
                        backgroundColor: Colors.green,
                      ),
                    );

                    await _loadData();
                    setState(() => _currentIndex = 1); // Chuyển sang tab Lịch sử
                  },
                  child: const Text('XÁC NHẬN ĐẶT LỊCH'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildBookingTab(),
      _buildHistoryTab(),
      _buildProfileTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Barber Booking', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.brown,
        centerTitle: true,
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.orangeAccent,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        elevation: 10,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.content_cut), label: 'Đặt lịch'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Lịch sử'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Cá nhân'),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 1: CHỌN KIỂU TÓC → MỞ DIALOG CHỌN THỢ + NGÀY GIỜ
  // =========================================================================
  Widget _buildBookingTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _hairstyles.length,
      itemBuilder: (context, index) {
        final item = _hairstyles[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.brown[100],
              child: const Icon(Icons.face, color: Colors.brown),
            ),
            title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              'Giá: ${formatCurrency.format(item['price'])}',
              style: const TextStyle(color: Colors.redAccent),
            ),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => _showBookingDialog(item['id'], item['name']),
              child: const Text('Chọn'),
            ),
          ),
        );
      },
    );
  }

  // =========================================================================
  // TAB 2: LỊCH SỬ (HIỂN THỊ THÊM TÊN THỢ)
  // =========================================================================
  Widget _buildHistoryTab() {
    if (_history.isEmpty) {
      return const Center(
        child: Text(
          'Bạn chưa có lịch sử đặt cắt tóc nào.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _history.length,
      itemBuilder: (context, index) {
        final item = _history[index];
        final isPending = item['status'] == 'pending';
        final isApproved = item['status'] == 'approved';

        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: ListTile(
            title: Text(
              item['style_name'],
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                'Thời gian: ${item['date_time']}\n'
                    'Thợ: ${item['barber_name']}\n'
                    'Giá: ${formatCurrency.format(item['price'])}',
              ),
            ),
            isThreeLine: true,
            trailing: Chip(
              label: Text(
                isPending ? 'Chờ duyệt' : (isApproved ? 'Đã duyệt' : 'Từ chối'),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              backgroundColor: isPending
                  ? Colors.orange
                  : (isApproved ? Colors.green : Colors.red),
            ),
          ),
        );
      },
    );
  }

  // =========================================================================
  // TAB 3: THÔNG TIN CÁ NHÂN & ĐĂNG XUẤT (không thay đổi)
  // =========================================================================
  Widget _buildProfileTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.orangeAccent,
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(
              widget.user.username.toUpperCase(),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.brown),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.brown[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Thành viên',
                style: TextStyle(color: Colors.brown[800], fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[400],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
                icon: const Icon(Icons.logout),
                label: const Text(
                  'Đăng Xuất',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}