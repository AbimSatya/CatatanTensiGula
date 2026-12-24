# Catatan Tensi & Gula

Aplikasi Android (Flutter) untuk tugas **Catatan Tekanan Darah dan Gula Darah**.
Tampilan mengikuti **desain v2** (gradien teal–biru, font Plus Jakarta Sans).

## Fitur (sesuai tugas, tidak kurang tidak lebih)
- Profil pengguna (nama, usia, jenis kelamin)
- Catat tekanan darah: sistolik, diastolik, nadi, tanggal & waktu
- Catat gula darah puasa
- Kategori otomatis
  - Tekanan darah: Normal (<120 dan <80), Meningkat (120–129 dan <80), Hipertensi tahap 1 (130–139 atau 80–89), Hipertensi tahap 2 (≥140 atau ≥90). Kalau beda kategori, dipakai yang lebih tinggi.
  - Gula darah puasa: Normal (<100), Prediabetes (100–125), Tinggi (≥126)
- Validasi: sistolik 70–250, diastolik 40–150, sistolik harus lebih besar dari diastolik
- Riwayat (filter Semua / Tekanan Darah / Gula Darah) + rata-rata 7 hari
- Bonus: grafik tekanan darah 30 hari terakhir

Data disimpan di HP (SQLite), tanpa login dan tanpa internet.

## Cara menjalankan di HP (Windows, PowerShell)
1. Di HP: aktifkan **Opsi pengembang** → **USB debugging**, lalu colok ke PC dengan kabel USB dan pilih "Izinkan" di HP.
2. Buka PowerShell baru, lalu:

```powershell
adb devices
cd D:\CatatanTensiGula
flutter pub get
flutter run
```

Perintah lain:
- `flutter test` — menjalankan semua tes
- `flutter analyze` — cek kode
- `flutter build apk --release --split-per-abi` — membuat APK untuk dibagikan

## Struktur kode
- `lib/domain/` — aturan kategori, validasi, rata-rata 7 hari (logika murni, dites di `test/domain_test.dart`)
- `lib/data/` — penyimpanan lokal (sqflite)
- `lib/state/` — provider Riverpod
- `lib/ui/tokens.dart` — warna, font, bayangan dari desain v2
- `lib/ui/icons.dart` — ikon SVG persis dari desain v2
- `lib/ui/screens/` — 6 layar: Beranda, Catat Tekanan Darah, Catat Gula Darah Puasa, Riwayat, Grafik, Profil
