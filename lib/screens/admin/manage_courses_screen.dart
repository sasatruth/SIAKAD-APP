import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/app_colors.dart';
import '../../services/firestore_service.dart';
import '../../widgets/custom_text_field.dart';

class ManageCoursesScreen extends StatefulWidget {
  const ManageCoursesScreen({super.key});

  @override
  State<ManageCoursesScreen> createState() => _ManageCoursesScreenState();
}

class _ManageCoursesScreenState extends State<ManageCoursesScreen> {
  final _service = FirestoreService();

  final _kodeCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  final _sksCtrl = TextEditingController();
  final _semesterCtrl = TextEditingController();

  void _showAddCourseDialog() {
    _kodeCtrl.clear();
    _namaCtrl.clear();
    _sksCtrl.clear();
    _semesterCtrl.clear();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Tambah Mata Kuliah'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                CustomTextField(controller: _kodeCtrl, label: 'Kode Matkul'),
                const SizedBox(height: 12),
                CustomTextField(controller: _namaCtrl, label: 'Nama Matkul'),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _sksCtrl,
                  label: 'SKS',
                  keyboardType: TextInputType.number,
                ),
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
                await _service.addCourse(
                  kode: _kodeCtrl.text.trim(),
                  nama: _namaCtrl.text.trim(),
                  sks: int.tryParse(_sksCtrl.text) ?? 0,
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

  Future<void> _deleteCourse(String id) async {
    await _service.deleteCourse(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Mata Kuliah'),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: _showAddCourseDialog,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _service.getCourses(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final courses = snapshot.data!.docs;

          if (courses.isEmpty) {
            return const Center(child: Text('Belum ada mata kuliah'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final doc = courses[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.book, color: AppColors.primary),
                  title: Text(data['nama'] ?? ''),
                  subtitle: Text(
                    '${data['kode']} | ${data['sks']} SKS | Semester ${data['semester']}',
                  ),
                  trailing: IconButton(
                    color: AppColors.error,
                    onPressed: () => _deleteCourse(doc.id),
                    icon: const Icon(Icons.delete),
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