class CourseModel {
  final String id;
  final String kode;
  final String nama;
  final int sks;
  final String semester;

  CourseModel({
    required this.id,
    required this.kode,
    required this.nama,
    required this.sks,
    required this.semester,
  });

  Map<String, dynamic> toMap() {
    return {
      'kode': kode,
      'nama': nama,
      'sks': sks,
      'semester': semester,
    };
  }

  factory CourseModel.fromMap(String id, Map<String, dynamic> map) {
    return CourseModel(
      id: id,
      kode: map['kode'] ?? '',
      nama: map['nama'] ?? '',
      sks: map['sks'] ?? 0,
      semester: map['semester'] ?? '',
    );
  }
}