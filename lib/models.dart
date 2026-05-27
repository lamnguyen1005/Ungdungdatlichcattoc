class User {
  int? id;
  String username;
  String password;
  String role;

  User({this.id, required this.username, required this.password, required this.role});
}

class Hairstyle {
  int? id;
  String name;
  double price;

  Hairstyle({this.id, required this.name, required this.price});
}

class Barber {
  int? id;
  String name;
  String specialty;
  String? phone;

  Barber({
    this.id,
    required this.name,
    required this.specialty,
    this.phone,
  });
}

class Appointment {
  int? id;
  int userId;
  int hairstyleId;
  int barberId;           // ← THÊM MỚI
  String dateTime;
  String status;

  Appointment({
    this.id,
    required this.userId,
    required this.hairstyleId,
    required this.barberId,
    required this.dateTime,
    this.status = 'pending'
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'hairstyle_id': hairstyleId,
      'barber_id': barberId,
      'date_time': dateTime,
      'status': status
    };
  }
}