class GradeModel {
  final String id;
  final String uid;
  final String namaMahasiswa;
  final String matkul;
  final String nilai;
  final String semester;

  GradeModel({
    required this.id,
    required this.uid,
    required this.namaMahasiswa,
    required this.matkul,
    required this.nilai,
    required this.semester,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'namaMahasiswa': namaMahasiswa,
      'matkul': matkul,
      'nilai': nilai,
      'semester': semester,
      'createdAt': DateTime.now(),
    };
  }

  factory GradeModel.fromMap(String id, Map<String, dynamic> map) {
    return GradeModel(
      id: id,
      uid: map['uid'] ?? '',
      namaMahasiswa: map['namaMahasiswa'] ?? '',
      matkul: map['matkul'] ?? '',
      nilai: map['nilai'] ?? '',
      semester: map['semester'] ?? '',
    );
  }
}