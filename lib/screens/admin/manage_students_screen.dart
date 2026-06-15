import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/app_colors.dart';
import '../../services/firestore_service.dart';
// ignore: unused_import
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ManageStudentsScreen extends StatefulWidget {
  const ManageStudentsScreen({super.key});

  @override
  State<ManageStudentsScreen> createState() => _ManageStudentsScreenState();
}

class _ManageStudentsScreenState extends State<ManageStudentsScreen> {
  final _service = FirestoreService();

  final _uidCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _nimCtrl = TextEditingController();
  final _semesterCtrl = TextEditingController();

  void _showAddStudentDialog() {
    _uidCtrl.clear();
    _namaCtrl.clear();
    _emailCtrl.clear();
    _nimCtrl.clear();
    _semesterCtrl.clear();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Tambah Mahasiswa'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                CustomTextField(controller: _uidCtrl, label: 'UID Firebase Auth'),
                const SizedBox(height: 12),
                CustomTextField(controller: _namaCtrl, label: 'Nama'),
                const SizedBox(height: 12),
                CustomTextField(controller: _emailCtrl, label: 'Email'),
                const SizedBox(height: 12),
                CustomTextField(controller: _nimCtrl, label: 'NIM'),
                const SizedBox(height: 12),
                CustomTextField(controller: _semesterCtrl, label: 'Semester'),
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
                await _service.addStudent(
                  uid: _uidCtrl.text.trim(),
                  nama: _namaCtrl.text.trim(),
                  email: _emailCtrl.text.trim(),
                  nim: _nimCtrl.text.trim(),
                  semester: _semesterCtrl.text.trim(),
                );

                if (!mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  void _showEditStudentDialog(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    _namaCtrl.text = data['nama'] ?? '';
    _nimCtrl.text = data['nim'] ?? '';
    _semesterCtrl.text = data['semester'] ?? '';

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Edit Mahasiswa'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(controller: _namaCtrl, label: 'Nama'),
              const SizedBox(height: 12),
              CustomTextField(controller: _nimCtrl, label: 'NIM'),
              const SizedBox(height: 12),
              CustomTextField(controller: _semesterCtrl, label: 'Semester'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                await _service.updateStudent(
                  uid: doc.id,
                  nama: _namaCtrl.text.trim(),
                  nim: _nimCtrl.text.trim(),
                  semester: _semesterCtrl.text.trim(),
                );

                if (!mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteStudent(String uid) async {
    await _service.deleteStudent(uid);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Mahasiswa'),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: _showAddStudentDialog,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _service.getStudents(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final students = snapshot.data!.docs;

          if (students.isEmpty) {
            return const Center(child: Text('Belum ada data mahasiswa'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: students.length,
            itemBuilder: (context, index) {
              final doc = students[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(data['nama'] ?? ''),
                  subtitle: Text(
                    'NIM: ${data['nim']} | Semester: ${data['semester']}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        color: AppColors.warning,
                        onPressed: () => _showEditStudentDialog(doc),
                        icon: const Icon(Icons.edit),
                      ),
                      IconButton(
                        color: AppColors.error,
                        onPressed: () => _deleteStudent(doc.id),
                        icon: const Icon(Icons.delete),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}