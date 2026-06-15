import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server/gmail.dart';
import 'package:flutter/foundation.dart';
class EmailService {
  static Future<void> sendGradeEmail({
    required String toEmail,
    required String studentName,
    required String course,
    required String grade,
  }) async {

    String username = 'sbillah075@gmail.com';
    String password = 'fgjc hjzm aqfe anuk';

    final smtpServer = gmail(username, password);

    final message = Message()
      ..from = Address(username, 'SIAKAD Mobile')
      ..recipients.add(toEmail)
      ..subject = 'Nilai Baru Telah Ditambahkan'
      ..text =
          'Halo $studentName,\n\n'
          'Nilai mata kuliah $course sudah keluar.\n'
          'Nilai kamu: $grade\n\n'
          'Terima kasih.';

    try {
      await send(message, smtpServer);
      debugPrint('Email berhasil dikirim');
    } catch (e) {
      debugPrint('Email gagal dikirim: $e');
    }
  }
}