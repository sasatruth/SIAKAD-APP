import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // =========================
  // USERS / MAHASISWA
  // =========================

  Stream<QuerySnapshot> getStudents() {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'mahasiswa')
        .snapshots();
  }

  Future<void> addStudent({
    required String uid,
    required String nama,
    required String email,
    required String nim,
    required String semester,
  }) async {
    await _db.collection('users').doc(uid).set({
      'uid': uid,
      'nama': nama,
      'email': email,
      'nim': nim,
      'semester': semester,
      'role': 'mahasiswa',
    });
  }

  Future<void> updateStudent({
    required String uid,
    required String nama,
    required String nim,
    required String semester,
  }) async {
    await _db.collection('users').doc(uid).update({
      'nama': nama,
      'nim': nim,
      'semester': semester,
    });
  }

  Future<void> deleteStudent(String uid) async {
    await _db.collection('users').doc(uid).delete();
  }

  // =========================
  // COURSES / MATA KULIAH
  // =========================

  Stream<QuerySnapshot> getCourses() {
    return _db.collection('courses').snapshots();
  }

  Future<void> addCourse({
    required String kode,
    required String nama,
    required int sks,
    required String semester,
  }) async {
    await _db.collection('courses').add({
      'kode': kode,
      'nama': nama,
      'sks': sks,
      'semester': semester,
    });
  }

  Future<void> deleteCourse(String id) async {
    await _db.collection('courses').doc(id).delete();
  }

  // =========================
// GRADES / NILAI
// =========================

Stream<QuerySnapshot> getGrades() {
  return _db.collection('grades').snapshots();
}

Stream<QuerySnapshot> getStudentGrades(String emailMahasiswa) {
  return _db
      .collection('grades')
      .where('emailMahasiswa', isEqualTo: emailMahasiswa)
      .snapshots();
}

Future<void> addGrade({
  required String emailMahasiswa,
  required String namaMahasiswa,
  required String matkul,
  required String nilai,
  required String semester,
}) async {
  await _db.collection('grades').add({
    'emailMahasiswa': emailMahasiswa,
    'namaMahasiswa': namaMahasiswa,
    'matkul': matkul,
    'nilai': nilai,
    'semester': semester,
    'createdAt': FieldValue.serverTimestamp(),
  });
}

  // =========================
  // KRS
  // =========================

  Stream<QuerySnapshot> getStudentKrs(String emailMahasiswa) {
  return _db
      .collection('krs')
      .where('emailMahasiswa', isEqualTo: emailMahasiswa)
      .snapshots();
}

  Future<void> addKrs({
  required String emailMahasiswa,
  required String courseId,
  required String namaMatkul,
  required int sks,
  required String semester,
}) async {
  await _db.collection('krs').add({
    'emailMahasiswa': emailMahasiswa,
    'courseId': courseId,
    'namaMatkul': namaMatkul,
    'sks': sks,
    'semester': semester,
    'createdAt': FieldValue.serverTimestamp(),
  });
}
}