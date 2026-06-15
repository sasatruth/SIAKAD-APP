class KrsModel {
  final String id;
  final String uid;
  final String courseId;
  final String namaMatkul;
  final int sks;
  final String semester;

  KrsModel({
    required this.id,
    required this.uid,
    required this.courseId,
    required this.namaMatkul,
    required this.sks,
    required this.semester,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'courseId': courseId,
      'namaMatkul': namaMatkul,
      'sks': sks,
      'semester': semester,
      'createdAt': DateTime.now(),
    };
  }

  factory KrsModel.fromMap(String id, Map<String, dynamic> map) {
    return KrsModel(
      id: id,
      uid: map['uid'] ?? '',
      courseId: map['courseId'] ?? '',
      namaMatkul: map['namaMatkul'] ?? '',
      sks: map['sks'] ?? 0,
      semester: map['semester'] ?? '',
    );
  }
}