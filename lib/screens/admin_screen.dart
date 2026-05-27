import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database_helper.dart';
import 'login_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const AppointmentsTab(),
    const HairstylesTab(),
    const BarbersTab(),
    const StatisticsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.brown[900],
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Đăng xuất',
            onPressed: () => Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const LoginScreen())),
          )
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.black87,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        elevation: 10,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Lịch hẹn'),
          BottomNavigationBarItem(icon: Icon(Icons.cut), label: 'Kiểu tóc'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Thợ cắt'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Thống kê'),
        ],
      ),
    );
  }
}

// =========================================================================
// TAB 1: QUẢN LÝ LỊCH HẸN (không cần Scaffold)
// =========================================================================
class AppointmentsTab extends StatefulWidget {
  const AppointmentsTab({super.key});
  @override
  State<AppointmentsTab> createState() => _AppointmentsTabState();
}

class _AppointmentsTabState extends State<AppointmentsTab> {
  final _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _appointments = [];
  List<Map<String, dynamic>> _clients = [];
  List<Map<String, dynamic>> _hairstyles = [];
  List<Map<String, dynamic>> _barbers = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final appts = await _dbHelper.getAllAppointments();
    final clients = await _dbHelper.getClients();
    final styles = await _dbHelper.getHairstyles();
    final barbersList = await _dbHelper.getBarbers();
    if (!mounted) return;
    setState(() {
      _appointments = appts;
      _clients = clients;
      _hairstyles = styles;
      _barbers = barbersList;
    });
  }

  void _updateStatus(int id, String status) async {
    await _dbHelper.updateAppointmentStatus(id, status);
    _loadData();
  }

  void _deleteAppointment(int id) async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xác nhận xóa', style: TextStyle(color: Colors.brown, fontWeight: FontWeight.bold)),
        content: const Text('Bạn có chắc chắn muốn xóa lịch hẹn này không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            onPressed: () async {
              await _dbHelper.deleteAppointment(id);
              if (!mounted) return;
              Navigator.pop(context);
              _loadData();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa lịch hẹn!')));
            },
            child: const Text('Xóa'),
          )
        ],
      ),
    );
  }

  void _showEditAppointmentForm({
    required int id,
    required int currentUserId,
    required int currentStyleId,
    required int currentBarberId,
    required String currentDateTime,
  }) {
    int selectedUser = currentUserId;
    int selectedStyle = currentStyleId;
    int selectedBarber = currentBarberId;
    String selectedDateString = currentDateTime;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Sửa Lịch Hẹn', style: TextStyle(color: Colors.brown, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      value: selectedUser,
                      decoration: InputDecoration(
                        labelText: 'Khách hàng (Chỉ xem)',
                        border: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.brown[900]!, width: 2)),
                        labelStyle: const TextStyle(color: Colors.black87),
                      ),
                      items: _clients.map((client) => DropdownMenuItem<int>(
                        value: client['id'],
                        child: Text(client['username']),
                      )).toList(),
                      onChanged: null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: selectedStyle,
                      decoration: InputDecoration(
                        labelText: 'Kiểu tóc',
                        border: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.brown[900]!, width: 2)),
                        labelStyle: const TextStyle(color: Colors.black87),
                      ),
                      items: _hairstyles.map((style) => DropdownMenuItem<int>(
                        value: style['id'],
                        child: Text(style['name']),
                      )).toList(),
                      onChanged: (val) => setDialogState(() => selectedStyle = val!),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: selectedBarber,
                      decoration: InputDecoration(
                        labelText: 'Thợ cắt tóc',
                        border: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.brown[900]!, width: 2)),
                        labelStyle: const TextStyle(color: Colors.black87),
                      ),
                      items: _barbers.map((barber) => DropdownMenuItem<int>(
                        value: barber['id'],
                        child: Text('${barber['name']} - ${barber['specialty']}'),
                      )).toList(),
                      onChanged: (val) => setDialogState(() => selectedBarber = val!),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now().subtract(const Duration(days: 365)),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date == null) return;
                        if (!context.mounted) return;
                        final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                        if (time == null) return;
                        final dateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                        setDialogState(() => selectedDateString = DateFormat('dd/MM/yyyy HH:mm').format(dateTime));
                      },
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Ngày & Giờ',
                          border: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.brown[900]!, width: 2)),
                          labelStyle: const TextStyle(color: Colors.black87),
                        ),
                        child: Text(selectedDateString),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy', style: TextStyle(color: Colors.grey))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.brown[900], foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  onPressed: () async {
                    if (selectedDateString.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng điền đủ thông tin!')));
                      return;
                    }
                    await _dbHelper.editAppointment(id, selectedStyle, selectedBarber, selectedDateString);
                    if (!mounted) return;
                    Navigator.pop(context);
                    _loadData();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lưu thành công!')));
                  },
                  child: const Text('Lưu'),
                )
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return _appointments.isEmpty
        ? const Center(child: Text('Chưa có lịch hẹn nào.'))
        : ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _appointments.length,
      itemBuilder: (context, index) {
        final item = _appointments[index];
        final isPending = item['status'] == 'pending';
        return Card(
          elevation: 3,
          margin: const EdgeInsets.symmetric(vertical: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Khách: ${item['username']}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Chip(
                      label: Text(
                        isPending ? 'Chờ duyệt' : (item['status'] == 'approved' ? 'Đã duyệt' : 'Từ chối'),
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      backgroundColor: isPending ? Colors.brown[700] : (item['status'] == 'approved' ? Colors.green : Colors.red),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('💇 Kiểu tóc: ${item['style_name']}', overflow: TextOverflow.ellipsis, maxLines: 1, style: TextStyle(color: Colors.grey[800])),
                const SizedBox(height: 4),
                Text('👨‍🦰 Thợ: ${item['barber_name']}', overflow: TextOverflow.ellipsis, maxLines: 1, style: TextStyle(color: Colors.grey[800])),
                const SizedBox(height: 4),
                Text('⏰ Thời gian: ${item['date_time']}', overflow: TextOverflow.ellipsis, maxLines: 1, style: TextStyle(color: Colors.grey[800])),
                Divider(color: Colors.grey[300], thickness: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(icon: Icon(Icons.edit, color: Colors.brown[700]), onPressed: () => _showEditAppointmentForm(id: item['id'], currentUserId: item['user_id'], currentStyleId: item['hairstyle_id'], currentBarberId: item['barber_id'], currentDateTime: item['date_time']), tooltip: 'Sửa lịch hẹn'),
                        IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => _deleteAppointment(item['id']), tooltip: 'Xóa lịch hẹn'),
                      ],
                    ),
                    if (isPending) ...[
                      Row(
                        children: [
                          IconButton(icon: const Icon(Icons.cancel, color: Colors.redAccent), onPressed: () => _updateStatus(item['id'], 'rejected'), tooltip: 'Từ chối'),
                          ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), onPressed: () => _updateStatus(item['id'], 'approved'), icon: const Icon(Icons.check, size: 18), label: const Text('Duyệt')),
                        ],
                      )
                    ]
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

// =========================================================================
// TAB 2: QUẢN LÝ KIỂU TÓC (có Scaffold để dùng floatingActionButton)
// =========================================================================
class HairstylesTab extends StatefulWidget {
  const HairstylesTab({super.key});
  @override
  State<HairstylesTab> createState() => _HairstylesTabState();
}

class _HairstylesTabState extends State<HairstylesTab> {
  final _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _hairstyles = [];
  final formatCurrency = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _dbHelper.getHairstyles();
    setState(() => _hairstyles = data);
  }

  void _showFormDialog({int? id, String? currentName, double? currentPrice}) {
    final nameCtrl = TextEditingController(text: currentName);
    final priceCtrl = TextEditingController(text: currentPrice?.toString());
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(id == null ? 'Thêm Kiểu Tóc Mới' : 'Sửa Kiểu Tóc', style: const TextStyle(color: Colors.brown, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: 'Tên kiểu tóc',
                border: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.brown[900]!, width: 2)),
                labelStyle: const TextStyle(color: Colors.black87),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Giá tiền (VNĐ)',
                border: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.brown[900]!, width: 2)),
                labelStyle: const TextStyle(color: Colors.black87),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.brown[900], foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            onPressed: () async {
              if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty) return;
              if (id == null) {
                await _dbHelper.addHairstyle(nameCtrl.text, double.parse(priceCtrl.text));
              } else {
                await _dbHelper.updateHairstyle(id, nameCtrl.text, double.parse(priceCtrl.text));
              }
              if (!mounted) return;
              Navigator.pop(context);
              _loadData();
            },
            child: const Text('Lưu'),
          )
        ],
      ),
    );
  }

  void _deleteHairstyle(int id) async {
    await _dbHelper.deleteHairstyle(id);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _hairstyles.length,
        itemBuilder: (context, index) {
          final item = _hairstyles[index];
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: Colors.black87, child: const Icon(Icons.cut, color: Colors.white)),
              title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
              subtitle: Text(formatCurrency.format(item['price']), style: TextStyle(color: Colors.grey[700])),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: Icon(Icons.edit, color: Colors.brown[700]), onPressed: () => _showFormDialog(id: item['id'], currentName: item['name'], currentPrice: item['price'])),
                  IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => _deleteHairstyle(item['id'])),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showFormDialog(),
        backgroundColor: Colors.brown[900],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Thêm mới'),
      ),
    );
  }
}

// =========================================================================
// TAB 3: QUẢN LÝ THỢ CẮT TÓC (có Scaffold để dùng floatingActionButton)
// =========================================================================
class BarbersTab extends StatefulWidget {
  const BarbersTab({super.key});
  @override
  State<BarbersTab> createState() => _BarbersTabState();
}

class _BarbersTabState extends State<BarbersTab> {
  final _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _barbers = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _dbHelper.getBarbers();
    setState(() => _barbers = data);
  }

  void _showFormDialog({int? id, String? currentName, String? currentSpecialty, String? currentPhone}) {
    final nameCtrl = TextEditingController(text: currentName);
    final specialtyCtrl = TextEditingController(text: currentSpecialty);
    final phoneCtrl = TextEditingController(text: currentPhone);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(id == null ? 'Thêm Thợ Mới' : 'Sửa Thông Tin Thợ', style: const TextStyle(color: Colors.brown, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: 'Tên thợ',
                border: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.brown[900]!, width: 2)),
                labelStyle: const TextStyle(color: Colors.black87),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: specialtyCtrl,
              decoration: InputDecoration(
                labelText: 'Chuyên môn',
                border: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.brown[900]!, width: 2)),
                labelStyle: const TextStyle(color: Colors.black87),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Số điện thoại',
                border: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black87)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.brown[900]!, width: 2)),
                labelStyle: const TextStyle(color: Colors.black87),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.brown[900], foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            onPressed: () async {
              if (nameCtrl.text.isEmpty) return;
              if (id == null) {
                await _dbHelper.addBarber(nameCtrl.text, specialtyCtrl.text, phoneCtrl.text);
              } else {
                await _dbHelper.updateBarber(id, nameCtrl.text, specialtyCtrl.text, phoneCtrl.text);
              }
              if (!mounted) return;
              Navigator.pop(context);
              _loadData();
            },
            child: const Text('Lưu'),
          )
        ],
      ),
    );
  }

  void _deleteBarber(int id) async {
    await _dbHelper.deleteBarber(id);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _barbers.length,
        itemBuilder: (context, index) {
          final item = _barbers[index];
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: Colors.black87, child: const Icon(Icons.person, color: Colors.white)),
              title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item['specialty'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                  Text('☎️ ${item['phone'] ?? "Chưa có"}', style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: Icon(Icons.edit, color: Colors.brown[700]), onPressed: () => _showFormDialog(id: item['id'], currentName: item['name'], currentSpecialty: item['specialty'], currentPhone: item['phone'])),
                  IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => _deleteBarber(item['id'])),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showFormDialog(),
        backgroundColor: Colors.brown[900],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Thêm thợ'),
      ),
    );
  }
}

// =========================================================================
// TAB 4: THỐNG KÊ (không cần Scaffold)
// =========================================================================
class StatisticsTab extends StatefulWidget {
  const StatisticsTab({super.key});
  @override
  State<StatisticsTab> createState() => _StatisticsTabState();
}

class _StatisticsTabState extends State<StatisticsTab> {
  final _dbHelper = DatabaseHelper();
  Map<String, dynamic> _stats = {'revenue': 0.0, 'total_appointments': 0, 'pending_appointments': 0};
  final formatCurrency = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final data = await _dbHelper.getStatistics();
    setState(() => _stats = data);
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(colors: [color.withOpacity(0.7), color], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: Row(
          children: [
            CircleAvatar(radius: 30, backgroundColor: Colors.white24, child: Icon(icon, size: 30, color: Colors.white)),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadStats,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Tổng quan hệ thống', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 20),
          _buildStatCard('DOANH THU ƯỚC TÍNH', formatCurrency.format(_stats['revenue']), Icons.monetization_on, Colors.green),
          const SizedBox(height: 16),
          _buildStatCard('TỔNG LƯỢT ĐẶT LỊCH', '${_stats['total_appointments']} lượt', Icons.people, Colors.blue),
          const SizedBox(height: 16),
          _buildStatCard('ĐANG CHỜ DUYỆT', '${_stats['pending_appointments']} đơn', Icons.pending_actions, Colors.brown[700]!),
        ],
      ),
    );
  }
}