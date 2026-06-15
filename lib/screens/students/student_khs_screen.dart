import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/app_colors.dart';
import '../../services/firestore_service.dart';
import '../../services/pdf_service.dart';

class StudentKhsScreen extends StatefulWidget {
  const StudentKhsScreen({super.key});

  @override
  State<StudentKhsScreen> createState() => _StudentKhsScreenState();
}

class _StudentKhsScreenState extends State<StudentKhsScreen> {
  final service = FirestoreService();
  String selectedSemester = 'Semua';

  Future<Map<String, dynamic>> _getUserData(String email) async {
    final doc =
        await FirebaseFirestore.instance.collection('users').doc(email).get();
    return doc.data() ?? {};
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser!.email!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('KHS Mahasiswa'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: service.getStudentGrades(email),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var grades = snapshot.data!.docs;

          if (selectedSemester != 'Semua') {
            grades = grades.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return data['semester'] == selectedSemester;
            }).toList();
          }

          final gradeMaps = grades.map((doc) {
            return doc.data() as Map<String, dynamic>;
          }).toList();

          return Column(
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      final userData = await _getUserData(email);

                      await PdfService.generateKhsPdf(
                        nama: userData['nama'] ?? '',
                        nim: userData['nim'] ?? '',
                        grades: gradeMaps,
                      );
                    },
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Export PDF KHS'),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: grades.isEmpty
                    ? const Center(child: Text('Belum ada nilai'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: grades.length,
                        itemBuilder: (context, index) {
                          final data =
                              grades[index].data() as Map<String, dynamic>;

                          return Card(
                            child: ListTile(
                              leading: const Icon(
                                Icons.grade,
                                color: AppColors.primary,
                              ),
                              title: Text(data['matkul'] ?? ''),
                              subtitle: Text('Semester ${data['semester']}'),
                              trailing: CircleAvatar(
                                backgroundColor: AppColors.success,
                                child: Text(
                                  data['nilai'] ?? '',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}