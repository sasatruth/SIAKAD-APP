# 📱 SIAKAD Mobile

**Sistem Informasi Akademik berbasis mobile** yang dibangun menggunakan Flutter dan Firebase.
Aplikasi ini mendukung manajemen data akademik secara digital dengan sistem berbasis peran untuk Admin dan Mahasiswa.

---

## ✨ Fitur

### 👨‍💼 Admin
- Manajemen data mahasiswa (tambah, edit, hapus)
- Manajemen mata kuliah
- Pengaturan jadwal perkuliahan
- Input dan pembaruan nilai mahasiswa

### 🎓 Mahasiswa
- Melihat jadwal perkuliahan
- Melihat nilai akademik
- Manajemen profil pengguna

---

## 🛠️ Tech Stack

| Kategori | Teknologi |
|---|---|
| Framework | Flutter |
| Bahasa | Dart |
| Autentikasi | Firebase Authentication |
| Database | Cloud Firestore |
| Penyimpanan | Firebase Storage |

---

## 📁 Struktur Proyek
lib/

├── models/          # Data model & entitas

├── views/           # Tampilan UI per halaman

├── controllers/     # Logika bisnis & state management

├── services/        # Integrasi Firebase & API

├── widgets/         # Komponen UI yang dapat digunakan ulang

└── main.dart        # Entry point aplikasi

---

## 🚀 Memulai

### Prasyarat
- [Flutter SDK](https://flutter.dev/docs/get-started/install)
- [Dart SDK](https://dart.dev/get-dart)
- [Android Studio](https://developer.android.com/studio) atau [VS Code](https://code.visualstudio.com/)
- Akun [Firebase](https://firebase.google.com/)

### Instalasi

1. **Clone repositori**
```bash
   git clone https://github.com/sasatruth/siakad-mobile.git
   cd siakad-mobile
```

2. **Install dependensi**
```bash
   flutter pub get
```

3. **Konfigurasi Firebase**
   - Buat proyek di [Firebase Console](https://console.firebase.google.com/)
   - Download `google-services.json` → `android/app/`
   - Download `GoogleService-Info.plist` → `ios/Runner/`

4. **Jalankan aplikasi**
```bash
   flutter run
```

---

## 🔮 Pengembangan ke Depan

- [ ] Role-based access lebih granular
- [ ] Redesign UI/UX
- [ ] Notifikasi real-time (FCM)
- [ ] Dukungan mode offline
- [ ] Dashboard analitik Admin

---

## 🤝 Kontribusi

1. Fork repositori ini
2. Buat branch baru (`git checkout -b feature/NamaFitur`)
3. Commit perubahan (`git commit -m 'feat: tambah fitur X'`)
4. Push ke branch (`git push origin feature/NamaFitur`)
5. Buat Pull Request

---

## 📄 Lisensi

Proyek ini dilisensikan di bawah [MIT License](LICENSE).

---

## 👤 Author

**Salsabillah Syahputri** — Flutter Developer

> Jika bermanfaat, jangan lupa beri ⭐ pada repositori ini!
