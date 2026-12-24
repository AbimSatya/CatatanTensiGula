# Brief — Catatan Tekanan Darah dan Gula Darah

## Nama aplikasi
Catatan Tekanan Darah dan Gula Darah

## Jenis
Tugas kuliah — aplikasi mobile Android (Flutter). Tahap saat ini: **desain UI saja** (belum ada kode Flutter).

## Masalah
Pengguna ingin mencatat tekanan darah dan gula darah puasa secara rutin, lalu langsung tahu kategorinya tanpa harus menghitung sendiri, serta melihat riwayat dan rata-rata 7 hari terakhir.

## Fitur (persis sesuai spesifikasi tugas — tidak kurang, tidak lebih)
| No | Fitur |
|---|---|
| 1 | Profil pengguna |
| 2 | Catat tekanan darah (sistolik, diastolik, nadi, waktu) |
| 3 | Catat gula darah puasa |
| 4 | Kategori otomatis untuk setiap catatan |
| 5 | Riwayat dan rata-rata 7 hari |
| Bonus | Grafik tekanan darah 30 hari terakhir |

## Aturan bisnis
**Kategori tekanan darah**
| Kategori | Syarat |
|---|---|
| Normal | sistolik < 120 **dan** diastolik < 80 |
| Meningkat | sistolik 120–129 **dan** diastolik < 80 |
| Hipertensi tahap 1 | sistolik 130–139 **atau** diastolik 80–89 |
| Hipertensi tahap 2 | sistolik ≥ 140 **atau** diastolik ≥ 90 |

Jika sistolik dan diastolik masuk kategori berbeda, dipakai kategori yang **lebih tinggi**.

**Kategori gula darah puasa**
| Kategori | Syarat |
|---|---|
| Normal | < 100 mg/dL |
| Prediabetes | 100–125 mg/dL |
| Tinggi | ≥ 126 mg/dL |

**Validasi input tekanan darah**
- Sistolik: 70–250
- Diastolik: 40–150
- Sistolik harus lebih besar dari diastolik

**Contoh uji**
| Input | Hasil |
|---|---|
| 118/76 | Normal |
| 125/78 | Meningkat |
| 128/85 | Hipertensi tahap 1 |
| 145/88 | Hipertensi tahap 2 |
| 120/130 | Tidak valid |
| Gula 110 | Prediabetes |

## Disclaimer
Aplikasi ini untuk latihan, bukan alat diagnosis. Disclaimer singkat ditampilkan di Beranda dan Profil.

## Platform & gaya
- Platform: Android
- Gaya: warna kesehatan yang tenang (teal), kartu putih membulat, badge kategori berwarna (normal hijau, meningkat kuning, tahap 1 oranye, tahap 2 merah).
- Semua teks UI dalam Bahasa Indonesia.

## Asumsi
- Satu pengguna, tanpa login.
- Data disimpan lokal di HP (keputusan teknologi penyimpanan final di tahap build).
- Foto spesifikasi tugas tidak bisa dibuka oleh subagent (file pribadi); brief disusun dari ringkasan spesifikasi yang diberikan.
