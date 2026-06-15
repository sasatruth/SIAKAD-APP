class UserModel {
  final String uid;
  final String nama;
  final String email;
  final String role;
  final String nim;
  final String semester;

  UserModel({
    required this.uid,
    required this.nama,
    required this.email,
    required this.role,
    required this.nim,
    required this.semester,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'nama': nama,
      'email': email,
      'role': role,
      'nim': nim,
      'semester': semester,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      nama: map['nama'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'mahasiswa',
      nim: map['nim'] ?? '',
      semester: map['semester'] ?? '',
    );
  }
}