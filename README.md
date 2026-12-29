# Satuara — Flutter + Firebase + REST API

- **Nama:** (isi nama)
- **NIM:** (isi NIM)

Aplikasi chat Flutter dengan login Firebase dan backend REST API (`notification_api`, Flask + MySQL).

## Fitur

- Daftar akun dan login (Firebase Authentication)
- Chat antar pengguna dengan status centang dan kirim foto
- Notifikasi pesan baru (FCM)
- Kotak masuk notifikasi
- Ubah profil (nama, NIM, prodi)
- Rekam rute lari dan riwayatnya

## Struktur `lib/`

```text
lib/
├── models/                    # Model data chat
├── screens/                   # Halaman aplikasi
├── utils/                     # Format waktu
├── widgets/                   # Komponen tampilan
├── api_service.dart           # Request ke backend
├── firebase_options.dart      # Konfigurasi Firebase
├── main.dart                  # Titik awal dan halaman login
├── notification_service.dart  # Notifikasi
└── theme.dart                 # Warna dan gaya
```

## Cara Menjalankan

1. Nyalakan MySQL dan server `notification_api` (`python app.py`).
2. Jalankan aplikasi:
   ```bash
   flutter pub get
   flutter run -d chrome
   ```
3. Buat APK:
   ```bash
   flutter build apk --release
   ```

## Screenshot

## Screenshot Aplikasi

### Halaman Login
![Login](screenshots/login.png.jpeg)

### Halaman Chat
![Chat](screenshots/chat.png.jpeg)

### Halaman Ruang Chat
![Room](screenshots/room.png.jpeg)
