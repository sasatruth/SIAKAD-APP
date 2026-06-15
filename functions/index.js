const functions = require("firebase-functions");
const admin = require("firebase-admin");
const nodemailer = require("nodemailer");

admin.initializeApp();

const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: "sbillah075@gmail.com",
    pass: "fgjc hjzm aqfe anuk",
  },
});

exports.sendGradeEmail = functions.firestore
  .document("grades/{gradeId}")
  .onCreate(async (snap, context) => {
    const grade = snap.data();

    const userDoc = await admin
      .firestore()
      .collection("users")
      .doc(grade.uid)
      .get();

    const user = userDoc.data();

    if (!user || !user.email) {
      return null;
    }

    const mailOptions = {
      from: "SIAKAD Mobile <emailkampus@gmail.com>",
      to: user.email,
      subject: "Nilai Baru Telah Ditambahkan",
      text: `Halo ${user.nama}, nilai mata kuliah ${grade.matkul} sudah keluar. Nilai kamu: ${grade.nilai}`,
    };

    await transporter.sendMail(mailOptions);

    return null;
  });