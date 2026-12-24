# PRD — Catatan Tekanan Darah dan Gula Darah

## 1. Ringkasan
Aplikasi Android untuk mencatat tekanan darah (sistolik, diastolik, nadi, waktu) dan gula darah puasa. Setiap catatan otomatis diberi kategori sesuai aturan tugas. Pengguna dapat melihat riwayat, rata-rata 7 hari, profil, dan (bonus) grafik tekanan darah 30 hari terakhir. Aplikasi untuk latihan, bukan alat diagnosis.

## 2. Target pengguna
- Mahasiswa/pengguna yang ingin mencatat hasil pengukuran tekanan darah dan gula darah puasa sendiri.
- Satu pengguna per perangkat, tanpa akun.

## 3. User stories
1. Sebagai pengguna, saya ingin mengisi dan menyimpan **profil** saya (nama, usia, jenis kelamin).
2. Sebagai pengguna, saya ingin **mencatat tekanan darah** (sistolik, diastolik, nadi, waktu).
3. Sebagai pengguna, saya ingin **mencatat gula darah puasa** beserta waktunya.
4. Sebagai pengguna, saya ingin melihat **kategori otomatis** dari catatan saya (saat mengisi form dan di riwayat).
5. Sebagai pengguna, saya ingin diberi tahu jika input tekanan darah **tidak valid** (di luar rentang atau sistolik ≤ diastolik).
6. Sebagai pengguna, saya ingin melihat **riwayat** catatan dengan filter Tekanan Darah / Gula Darah.
7. Sebagai pengguna, saya ingin melihat **rata-rata 7 hari** tekanan darah dan gula darah puasa.
8. *(Bonus)* Sebagai pengguna, saya ingin melihat **grafik tekanan darah 30 hari terakhir**.

## 4. Daftar layar
| id | Nama | Tujuan | Komponen utama | Navigasi |
|---|---|---|---|---|
| `beranda` | Beranda | Ringkasan kondisi terakhir | Sapaan "Halo, Nyoman" + tanggal; kartu Tekanan Darah Terakhir (118/76, nadi, waktu, badge Normal); kartu Gula Darah Puasa Terakhir (110 mg/dL, badge Prediabetes); kartu Rata-rata 7 Hari (129/82 mmHg, 112 mg/dL); tombol **Catat Tekanan Darah** & **Catat Gula Darah Puasa**; disclaimer | Bottom nav → Riwayat, Grafik, Profil; tombol → form catat |
| `catat-tensi` | Catat Tekanan Darah | Input catatan tekanan darah dengan pratinjau kategori | Tombol kembali; input Sistolik (125), Diastolik (78), Nadi (76), Tanggal, Waktu; kartu **Kategori Otomatis** (Meningkat) + skala 4 kategori; tombol Simpan | Kembali / Simpan → Beranda |
| `catat-tensi-error` | Catat Tekanan Darah — Validasi Error | Menampilkan state input tidak valid (120/130) | Sama seperti `catat-tensi`, field sistolik & diastolik bergaris merah; pesan "Tidak valid: sistolik harus lebih besar dari diastolik."; kategori "—"; tombol Simpan nonaktif | Kembali → Beranda |
| `catat-gula` | Catat Gula Darah Puasa | Input catatan gula darah puasa dengan pratinjau kategori | Tombol kembali; input Gula darah puasa (110 mg/dL); Tanggal, Waktu; kartu **Kategori Otomatis** (Prediabetes) + skala 3 kategori; kartu acuan kategori gula; tombol Simpan | Kembali / Simpan → Beranda |
| `riwayat` | Riwayat & Rata-rata 7 Hari | Melihat semua catatan dan rata-rata 7 hari | Segmented filter **Semua / Tekanan Darah / Gula Darah**; kartu ringkas Rata-rata 7 Hari; daftar dikelompokkan per tanggal dengan ikon jenis, nilai, waktu, nadi, **badge kategori** | Bottom nav → Beranda, Grafik, Profil |
| `grafik` | Grafik Tekanan Darah 30 Hari *(Bonus)* | Melihat tren tekanan darah 30 hari terakhir | Label periode "10 Nov – 9 Des 2026"; grafik garis sistolik (teal) & diastolik (ungu); Ringkasan 30 hari (rata-rata, tertinggi, terendah); acuan kategori tekanan darah | Bottom nav → Beranda, Riwayat, Profil |
| `profil` | Profil Pengguna | Melihat dan mengubah profil | Avatar inisial "N"; nama Nyoman; form Data Diri (Nama, Usia, Jenis kelamin); tombol Simpan Profil; ringkasan jumlah catatan; disclaimer | Bottom nav → Beranda, Riwayat, Grafik |

Bottom navigation (4 tab): **Beranda · Riwayat · Grafik · Profil**. Form catat dibuka sebagai layar terpisah dengan tombol kembali (tanpa bottom nav).

## 5. Alur pengguna utama (kandidat tes E2E)
1. **Catat tekanan darah valid**: Beranda → Catat Tekanan Darah → isi 125 / 78 / nadi 76 → pratinjau "Meningkat" → Simpan → kembali ke Beranda, catatan muncul.
2. **Validasi tekanan darah**: Catat Tekanan Darah → isi 120 / 130 → pesan "Tidak valid: sistolik harus lebih besar dari diastolik." → Simpan nonaktif.
3. **Catat gula darah puasa**: Beranda → Catat Gula Darah Puasa → isi 110 → pratinjau "Prediabetes" → Simpan.
4. **Riwayat & rata-rata**: Bottom nav Riwayat → lihat daftar + rata-rata 7 hari → pilih filter "Tekanan Darah" / "Gula Darah".
5. **Profil**: Bottom nav Profil → ubah nama/usia/jenis kelamin → Simpan Profil.
6. *(Bonus)* **Grafik**: Bottom nav Grafik → lihat garis sistolik & diastolik 30 hari.

## 6. Aturan bisnis
### Kategori tekanan darah
| Kategori | Syarat | Warna badge |
|---|---|---|
| Normal | sistolik < 120 **dan** diastolik < 80 | Hijau |
| Meningkat | sistolik 120–129 **dan** diastolik < 80 | Kuning |
| Hipertensi tahap 1 | sistolik 130–139 **atau** diastolik 80–89 | Oranye |
| Hipertensi tahap 2 | sistolik ≥ 140 **atau** diastolik ≥ 90 | Merah |

Aturan penentuan: hitung kategori dari sistolik dan dari diastolik secara terpisah, lalu ambil yang **lebih tinggi**.
(Urutan tingkat: Normal < Meningkat < Hipertensi tahap 1 < Hipertensi tahap 2.)

### Kategori gula darah puasa
| Kategori | Syarat | Warna badge |
|---|---|---|
| Normal | < 100 mg/dL | Hijau |
| Prediabetes | 100–125 mg/dL | Kuning |
| Tinggi | ≥ 126 mg/dL | Merah |

### Validasi input tekanan darah
- Sistolik 70–250 mmHg.
- Diastolik 40–150 mmHg.
- Sistolik harus > diastolik.
- Jika tidak valid: tampilkan pesan error, kategori tidak dihitung, tombol Simpan nonaktif.

### Contoh uji
| Input | Hasil yang diharapkan |
|---|---|
| 118/76 | Normal |
| 125/78 | Meningkat |
| 128/85 | Hipertensi tahap 1 |
| 145/88 | Hipertensi tahap 2 |
| 120/130 | Tidak valid |
| Gula puasa 110 | Prediabetes |

### Rata-rata 7 hari
- Dihitung dari catatan dalam 7 hari terakhir termasuk hari ini (contoh desain: 3 – 9 Des 2026).
- Tekanan darah: rata-rata sistolik dan rata-rata diastolik. Gula: rata-rata nilai gula darah puasa.

## 7. Model data (disimpan lokal di HP)
> Teknologi penyimpanan lokal (mis. sqflite, hive, shared_preferences) ditentukan di tahap build. Tidak ada Supabase/login.

**profil** (satu baris)
| Kolom | Tipe | Contoh |
|---|---|---|
| id | int | 1 |
| nama | text | Nyoman |
| usia | int | 21 |
| jenis_kelamin | text | Laki-laki |

**catatan_tekanan_darah**
| Kolom | Tipe | Contoh |
|---|---|---|
| id | int | 1 |
| sistolik | int | 125 |
| diastolik | int | 78 |
| nadi | int | 76 |
| waktu | datetime | 2026-12-08 07:15 |
| kategori | text (dihitung) | Meningkat |

**catatan_gula_darah**
| Kolom | Tipe | Contoh |
|---|---|---|
| id | int | 1 |
| nilai | int (mg/dL) | 110 |
| waktu | datetime | 2026-12-09 06:15 |
| kategori | text (dihitung) | Prediabetes |

Kategori sebaiknya dihitung ulang dari nilai (tidak wajib disimpan) agar selalu konsisten dengan aturan.

## 8. Non-goals (tidak termasuk)
- Login / registrasi / akun.
- Notifikasi atau pengingat.
- Ekspor/berbagi data (PDF, CSV).
- Sinkronisasi cloud.
- Diagnosis medis atau saran pengobatan.
- Fitur lain di luar 5 fitur wajib + 1 bonus.

## 9. Asumsi
- Platform Android, satu pengguna, tanpa login; data lokal di HP.
- "Waktu" pada catatan = tanggal + jam pengukuran (default: saat ini, bisa diubah).
- Field profil: nama, usia, jenis kelamin (spesifikasi hanya menyebut "profil pengguna"; usia 21 dan jenis kelamin Laki-laki hanya contoh di desain).
- Validasi nadi dan gula darah tidak diatur di spesifikasi; diasumsikan hanya wajib diisi berupa angka positif.
- Pembulatan rata-rata: bilangan bulat terdekat (81,75 → 82; 80,6 → 81).
- Contoh data desain: 4 catatan tensi dalam 7 hari (118/76, 125/78, 128/85, 145/88) → rata-rata 129/82; 3 catatan gula (110, 96, 130) → rata-rata 112. Grafik 30 hari memakai 16 catatan contoh (termasuk 4 contoh uji di 6–9 Des) → rata-rata 126/81.
- Grafik tekanan darah 30 hari adalah fitur **bonus**; label "Bonus" hanya ada di dokumen ini, tidak di UI.
