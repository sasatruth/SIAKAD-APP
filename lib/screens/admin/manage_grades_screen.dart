import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/app_colors.dart';
import '../../services/firestore_service.dart';
import '../../widgets/custom_text_field.dart';
import '../../services/email_service.dart';

class ManageGradesScreen extends StatefulWidget {
  const ManageGradesScreen({super.key});

  @override
  State<ManageGradesScreen> createState() => _ManageGradesScreenState();
}

class _ManageGradesScreenState extends State<ManageGradesScreen> {
  final _service = FirestoreService();

  final _nilaiCtrl = TextEditingController();
  final _semesterCtrl = TextEditingController();

  String selectedSemester = 'Semua';

  String? selectedStudentEmail;
  String? selectedStudentName;
  String? selectedMatkul;

  void _showAddGradeDialog() {
    _nilaiCtrl.clear();
    _semesterCtrl.clear();

    selectedStudentEmail = null;
    selectedStudentName = null;
    selectedMatkul = null;

    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Tambah Nilai'),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    StreamBuilder<QuerySnapshot>(
                      stream: _service.getStudents(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const CircularProgressIndicator();
                        }

                        final students = snapshot.data!.docs;

                        return DropdownButtonFormField<String>(
                          initialValue: selectedStudentEmail,
                          decoration: const InputDecoration(
                            labelText: 'Pilih Mahasiswa',
                            border: OutlineInputBorder(),
                          ),
                          items: students.map((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            final email = data['email'] ?? '';

                            return DropdownMenuItem<String>(
                              value: email,
                              child: Text(data['nama'] ?? ''),
                            );
                          }).toList(),
                          onChanged: (value) {
                            final doc = students.firstWhere((studentDoc) {
                              final data =
                                  studentDoc.data() as Map<String, dynamic>;
                              return data['email'] == value;
                            });

                            final data = doc.data() as Map<String, dynamic>;

                            setDialogState(() {
                              selectedStudentEmail = data['email'] ?? '';
                              selectedStudentName = data['nama'] ?? '';
                              selectedMatkul = null;
                            });
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    if (selectedStudentEmail != null)
                      StreamBuilder<QuerySnapshot>(
                        stream: _service.getStudentKrs(selectedStudentEmail!),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const CircularProgressIndicator();
                          }

                          final krsList = snapshot.data!.docs;

                          if (krsList.isEmpty) {
                            return const Text(
                              'Mahasiswa ini belum mengambil KRS.',
                              style: TextStyle(color: AppColors.error),
                            );
                          }

                          return DropdownButtonFormField<String>(
                            initialValue: selectedMatkul,
                            decoration: const InputDecoration(
                              labelText: 'Pilih Mata Kuliah dari KRS',
                              border: OutlineInputBorder(),
                            ),
                            items: krsList.map((doc) {
                              final data = doc.data() as Map<String, dynamic>;

                              return DropdownMenuItem<String>(
                                value: data['namaMatkul'],
                                child: Text(
                                  '${data['namaMatkul']} | ${data['sks']} SKS',
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setDialogState(() {
                                selectedMatkul = value;
                              });
                            },
                          );
                        },
                      ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: _nilaiCtrl,
                      label: 'Nilai',
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: _semesterCtrl,
                      label: 'Semester',
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (selectedStudentEmail == null ||
                        selectedStudentName == null ||
                        selectedMatkul == null ||
                        _nilaiCtrl.text.trim().isEmpty ||
                        _semesterCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Lengkapi semua data terlebih dahulu.'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                      return;
                    }

                    try {
                      await _service.addGrade(
                        emailMahasiswa: selectedStudentEmail!,
                        namaMahasiswa: selectedStudentName!,
                        matkul: selectedMatkul!,
                        nilai: _nilaiCtrl.text.trim(),
                        semester: _semesterCtrl.text.trim(),
                      );

                      await EmailService.sendGradeEmail(
                        toEmail: selectedStudentEmail!,
                        studentName: selectedStudentName!,
                        course: selectedMatkul!,
                        grade: _nilaiCtrl.text.trim(),
                      );

                      if (!context.mounted) return;

                      Navigator.pop(context);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Nilai berhasil ditambahkan dan email terkirim.',
                          ),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Gagal menyimpan nilai: $e'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _nilaiCtrl.dispose();
    _semesterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Nilai'),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: _showAddGradeDialog,
        child: const Icon(Icons.add),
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
              stream: _service.getGrades(),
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

                if (grades.isEmpty) {
                  return const Center(child: Text('Belum ada nilai'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: grades.length,
                  itemBuilder: (context, index) {
                    final data = grades[index].data() as Map<String, dynamic>;

                    return Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.grade,
                          color: AppColors.primary,
                        ),
                        title: Text(data['matkul'] ?? ''),
                        subtitle: Text(
                          '${data['namaMahasiswa']} | Semester ${data['semester']}',
                        ),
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}