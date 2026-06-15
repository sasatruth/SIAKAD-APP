import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/app_colors.dart';
import '../../services/firestore_service.dart';

class StudentKrsScreen extends StatefulWidget {
  const StudentKrsScreen({super.key});

  @override
  State<StudentKrsScreen> createState() => _StudentKrsScreenState();
}

class _StudentKrsScreenState extends State<StudentKrsScreen> {
  final service = FirestoreService();
  String selectedSemester = 'Semua';

  @override
  Widget build(BuildContext context) {
    final emailMahasiswa = FirebaseAuth.instance.currentUser!.email!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('KRS Mahasiswa'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<String>(
              initialValue: selectedSemester,
              decoration: const InputDecoration(
                labelText: 'Filter Semester',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Semua', child: Text('Semua')),
                DropdownMenuItem(value: '1', child: Text('Semester 1')),
                DropdownMenuItem(value: '2', child: Text('Semester 2')),
                DropdownMenuItem(value: '3', child: Text('Semester 3')),
                DropdownMenuItem(value: '4', child: Text('Semester 4')),
                DropdownMenuItem(value: '5', child: Text('Semester 5')),
                DropdownMenuItem(value: '6', child: Text('Semester 6')),
              ],
              onChanged: (value) {
                setState(() {
                  selectedSemester = value!;
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: service.getCourses(),
              builder: (context, courseSnapshot) {
                if (!courseSnapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                return StreamBuilder<QuerySnapshot>(
                  stream: service.getStudentKrs(emailMahasiswa),
                  builder: (context, krsSnapshot) {
                    if (!krsSnapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    var courses = courseSnapshot.data!.docs;

                    if (selectedSemester != 'Semua') {
                      courses = courses.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return data['semester'] == selectedSemester;
                      }).toList();
                    }

                    final takenCourseIds = krsSnapshot.data!.docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return data['courseId'];
                    }).toList();

                    if (courses.isEmpty) {
                      return const Center(
                        child: Text('Belum ada mata kuliah pada semester ini'),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: courses.length,
                      itemBuilder: (context, index) {
                        final doc = courses[index];
                        final data = doc.data() as Map<String, dynamic>;

                        final isTaken = takenCourseIds.contains(doc.id);

                        return Card(
                          child: ListTile(
                            leading: Icon(
                              isTaken ? Icons.check_circle : Icons.book,
                              color: isTaken
                                  ? AppColors.success
                                  : AppColors.primary,
                            ),
                            title: Text(data['nama'] ?? ''),
                            subtitle: Text(
                              '${data['kode']} | ${data['sks']} SKS | Semester ${data['semester']}',
                            ),
                            trailing: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isTaken
                                    ? AppColors.success
                                    : AppColors.primary,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: isTaken
                                  ? null
                                  : () async {
                                      await service.addKrs(
                                        emailMahasiswa: emailMahasiswa,
                                        courseId: doc.id,
                                        namaMatkul: data['nama'],
                                        sks: data['sks'],
                                        semester: data['semester'],
                                      );

                                      if (!context.mounted) return;

                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${data['nama']} berhasil diambil',
                                          ),
                                          backgroundColor: AppColors.success,
                                        ),
                                      );
                                    },
                              child: Text(isTaken ? 'Diambil' : 'Ambil'),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}