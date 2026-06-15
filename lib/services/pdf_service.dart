import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfService {
  static Future<void> generateKhsPdf({
    required String nama,
    required String nim,
    required List<Map<String, dynamic>> grades,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  'KARTU HASIL STUDI',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Nama: $nama'),
              pw.Text('NIM: $nim'),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                headers: ['No', 'Mata Kuliah', 'Semester', 'Nilai'],
                data: List.generate(grades.length, (index) {
                  final item = grades[index];
                  return [
                    '${index + 1}',
                    item['matkul'],
                    item['semester'],
                    item['nilai'],
                  ];
                }),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }
}