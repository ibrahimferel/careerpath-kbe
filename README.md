# CareerPath-KBE: Skill-gap dan Career Path Advisor (IF ITS)

Final Project Rekayasa Sistem Berbasis Pengetahuan (EF234505), topik A4, Opsi A (Knowledge-Based System).
Sistem berbasis aturan di SWI-Prolog: dari transkrip dan peran target, sistem menyimpulkan skill dan level,
gap, status kesiapan (Siap / Hampir / Belum), rekomendasi mata kuliah (memenuhi prasyarat dan batas SKS), dan jejak penjelasan.

Anggota: Raynald Ramadhani Fachriansyah, Ferdian Ardra Hafizhan, Ibrahim Ferel, Afarrel Febryan Ghiffari Putra Andy.

## Cara menjalankan

Prasyarat SWI-Prolog 9 atau versi yang lebih baru (`swipl --version`).

```bash
swipl load.pl                                      # memuat KB final + aturan, lalu coba query di bawah
swipl load_contoh.pl                               # memuat versi contoh (skill, peran, pemetaan)
swipl -q -g run -t halt tests/cek_konsistensi.pl   # konsistensi data kurikulum, prasyarat, transkrip
swipl -q -g run -t halt tests/uji_aturan.pl        # uji aturan R1-R4 terhadap hitungan manual (semua harus PASS)
swipl -q -g run -t halt tests/uji_r5_r6.pl         # uji aturan R5 (what-if) dan R6 (jejak penjelasan)
swipl -q -g run_tests -t halt tests/uji_cq.pl      # uji antarmuka CQ1-CQ6
swipl -q -g run_tests -t halt tests/uji_web.pl     # uji integrasi HTTP dengan KB contoh
```

### Aplikasi web

Jalankan dari akar repo dan buka http://127.0.0.1:8080/ di browser. Server mendengarkan di loopback.

```bash
swipl -q -s app/run.pl -- contoh 8080
# Setelah fakta final lengkap, jalankan proses baru:
swipl -q -s app/run.pl -- final 8080
```

Argumen opsional, dengan default `contoh` dan port `8080`. Ganti port bila sudah dipakai.
Mode `contoh` memuat `load_contoh.pl` dan menampilkan indikator data sementara. Mode `final` memuat `load.pl`.
Kedua loader berbagi kurikulum, aturan, dan transkrip fiktif M-001 di `src/load_dasar.pl`.
Masing-masing loader memuat satu set fakta skill, peran, dan pemetaan. Gunakan proses Prolog baru saat beralih mode.
Mode final sudah memuat 29 skill, 4 peran, dan 31 kebutuhan dari dataset v0.2 bagian Farel.
Pemetaan mata kuliah di `kb/mengajarkan.pl` masih belum tersedia.

Isi semester dan IPS, lalu tulis satu mata kuliah dan nilai per baris, misalnya `EF234104 AB`.
Tombol **Muat contoh M-001** mengisi formulir dengan transkrip fiktif yang bisa diedit. Pilih target karier dan
target pembanding opsional, kemudian klik **Analisis transkrip**. Pada hasil, buka **Jejak aturan** untuk melihat
kesimpulan, fakta, data yang tidak ditemukan, dan hasil antara. Gunakan **Periksa mata kuliah** untuk melihat
keputusan dan alasan untuk satu kode mata kuliah.

Antarmuka Prolog tersedia melalui `use_module('app/cq').` setelah memuat salah satu KB. Gunakan
`cq1(M, Skill)`, `cq2(M, Peran, Gap)`, `cq3(M, Peran, Kesiapan)`, `cq4(M, Peran, Rekomendasi)`,
`cq5(M, Perbandingan)`, `cq_whatif(M, Asal, Baru, Simulasi)`, atau `cq6(M, Peran, MK, Alasan)`.
Predikat ini menyajikan hasil aturan R1–R6 sebagai dict atau daftar dict.

### Kontrak REST API

Panduan integrasi frontend terpisah, bentuk JSON, CORS, dan contoh fetch tersedia di [docs/API.md](docs/API.md).
Untuk memakai dataset bagian Farel, jalankan `swipl -q -s app/run.pl -- final 18767`.
Uji backend mode final dengan `swipl -q -g run_tests -t halt tests/uji_api_final.pl`.

| Metode dan rute | Masukan | Respons sukses |
| --- | --- | --- |
| `GET /api/katalog` | Tanpa badan | `mode`, `sementara`, daftar `mata_kuliah`, `skill`, `peran`, dan `nilai` dari KB |
| `GET /api/contoh` | Tanpa badan | `id`, `nama`, `semester`, `ips`, dan `transkrip` fiktif M-001 |
| `POST /api/analisis` | Profil, `target`, dan opsional `target_baru` | `target`, `skill` (CQ1), `gap` (CQ2), `kesiapan` (CQ3), `rekomendasi` (CQ4), `perbandingan` dan `what_if` (CQ5) |
| `POST /api/alasan` | Profil, `target`, dan `kode` mata kuliah | `target`, `kode`, `nama`, `status`, `alasan`, `penjelasan`, dan `jejak` (CQ6) |

Kirim `Content-Type: application/json` untuk POST. Untuk profil M-001, pakai properti `"profil": "m001"`.
Untuk profil manual, kirim `semester` sebagai bilangan bulat positif, `ips` sebagai angka 0–4, dan
`transkrip` sebagai daftar objek `{kode, nilai}`. Transkrip kosong diperbolehkan. Kode mata kuliah dan nilai
divalidasi terhadap KB. Kode lama dipetakan bila padanannya tersedia. Satu kode mata kuliah boleh muncul sekali
setelah normalisasi. Nilai E tercatat dalam transkrip dan tidak menghasilkan level. Fakta profil manual berlaku
di satu snapshot permintaan dan otomatis terbuang pada akhir analisis, termasuk ketika terjadi error.

```json
{"profil":"m001","target":"backend","target_baru":"data_ml"}
```

```json
{"semester":5,"ips":3.14,"transkrip":[{"kode":"EF234104","nilai":"C"}],"target":"backend","kode":"er234402"}
```

Respons POST juga memuat `mode` dan `sementara`. Untuk CQ1/CQ2, `level` dan `kode_mk` bernilai `null`
saat level tidak tersedia. `kurang` berarti level ada tetapi di bawah minimum, `belum_lulus` berarti ada mata
kuliah pengajar tanpa kelulusan, dan `tidak_diketahui` berarti pemetaan mata kuliah pengajar belum tersedia.
`rekomendasi` memuat `batas_sks`, `direkomendasikan`, dan `ditolak`. `perbandingan` memuat `peringkat`
dan `paling_cocok`. `what_if` bernilai `null` tanpa target pembanding. Jika diminta, `selisih` adalah
jumlah skill wajib belum terpenuhi untuk target baru dikurangi jumlah untuk target awal.

Objek `jejak` memuat `aturan`, `kesimpulan`, dan `premis`. Premis `fakta`, `tidak_ada`, dan `hasil`
memuat `isi` berupa teks term. Premis `sub` memuat `jejak` bersarang. Hasil CQ6 yang berstatus
`direkomendasikan` memiliki daftar `alasan` kosong dan tetap menyertakan kalimat serta jejak keputusan.
Permintaan gagal di rute API mengembalikan `{"error":{"kode":"...","pesan":"..."}}`. Status yang digunakan
adalah 400 untuk JSON tidak valid, 404 jika M-001 tidak tersedia, 405 untuk metode salah, 411 bila panjang
badan tidak dikirim, 413 di atas 64 KiB, 415 untuk tipe konten lain, 422 untuk nilai input tidak valid, dan 500
untuk kegagalan internal.

Tampilan memakai Georgia untuk judul agar laporan mudah dipindai, dan Segoe UI untuk formulir yang padat.
Panel transkrip dan laporan berdampingan pada layar lebar, lalu mengikuti urutan input ke hasil pada layar kecil.
Garis vertikal biru menandai ringkasan dan simulasi, sementara garis horizontal memisahkan kelompok hasil.
Desain antislop memakai energi 1, ritme 2, dan gerak 1. Tampilan menyediakan mode terang dan gelap.

### Query aturan

Contoh query:

```prolog
?- prasyarat_berlaku(ef234502, P).              % prasyarat Keamanan Informasi
?- matakuliah(K, N, SKS, 5, J).                 % mata kuliah semester 5
?- lulus(m001, K, Nilai), nilai_level(Nilai, L).
?- normalisasi_kode('EF4201', K).
```

Setelah `swipl load_contoh.pl`:

```prolog
?- laporan(m001, backend).                      % skill, gap, kesiapan, rekomendasi, dan penolakan
?- kesiapan(m001, data_ml, S).                  % siap | hampir | belum
?- rekomendasi(m001, backend, Rek, Ditolak).
?- alasan_tidak_direkomendasikan(m001, backend, er234402, A).

% R5: what-if peran lain (CQ5)
?- laporan_perbandingan(m001).                  % semua peran, dari yang paling cocok
?- peran_paling_cocok(m001, P, Ringkasan).
?- laporan_whatif(m001, backend, data_ml).      % ganti target peran lalu hitung ulang
?- whatif(m001, backend, data_ml, Hasil).

% R6: jejak penjelasan
?- laporan_penjelasan(m001, backend).           % semua kesimpulan R1-R4 sebagai kalimat
?- jelaskan_kesiapan(m001, backend, P), cetak_penjelasan(P).   % pohon aturan dan fakta
?- jelaskan_rekomendasi(m001, backend, er234402, P), cetak_penjelasan(P).   % CQ6
?- kalimat_rekomendasi(m001, backend, ef234607, Teks).
```

Bentuk keluaran terstruktur R6 untuk web atau query CQ: `penjelasan(Kesimpulan, Aturan, Premis)`, dengan premis
`fakta(F)` (fakta KB yang dipakai), `tidak_ada(F)` (negasi sebagai kegagalan), `hasil(H)` (hitungan antara), dan
`sub(Penjelasan)` (penjelasan aturan sebelumnya). Versi kalimat: `kalimat_skill/3`, `kalimat_kesiapan/3`, `kalimat_rekomendasi/4`.

## Struktur repo

```
load.pl                  memuat semua berkas
src/kode.pl              normalisasi kode mata kuliah (EF4201 -> ef234201)
src/load_dasar.pl        kurikulum, profil M-001, dan aturan yang dipakai kedua loader
kb/schema.pl             ringkasan skema fakta dan konvensi (BACA DULU)
kb/matakuliah.pl         111 mata kuliah (kurikulum IF ITS)          [Ferel]
kb/prasyarat.pl          51 prasyarat kutipan + 1 asumsi             [Ferel]
kb/nilai.pl              skala nilai dan konversi ke level skill     [Ferel]
kb/batas_sks.pl          batas SKS (Pasal 51 dan opsi satu angka)    [Ferel]
kb/transkrip/m001.pl     transkrip fiktif M-001                      [Ferel]
kb/skill.pl              29 skill dari dataset v0.2                  [Farel]
kb/peran.pl              4 peran dan 31 kebutuhan skill v0.2         [Farel]
kb/mengajarkan.pl        pemetaan MK ke skill (kosong, diisi)        [Raynald]
rules/rules.pl           aturan R1-R4 (skill, gap, kesiapan, rekomendasi) [Ferel]; R5 (what-if) dan R6 (penjelasan) [Raynald]
kb/contoh/               fakta CONTOH sementara untuk menguji aturan (bukan data final)
load_contoh.pl           memuat KB dasar + skill, peran, dan pemetaan contoh
app/cq.pl                antarmuka CQ1-CQ6 dan bentuk dict untuk hasil dan jejak [Ferdi]
app/server.pl            server HTTP, validasi REST, dan isolasi profil manual [Ferdi]
app/run.pl               perintah untuk menjalankan aplikasi web [Ferdi]
app/web/                 frontend HTML, CSS, dan Vanilla JavaScript [Ferdi]
tests/cek_konsistensi.pl pemeriksaan konsistensi data
tests/uji_aturan.pl      uji aturan R1-R4
tests/uji_r5_r6.pl       uji aturan R5-R6
tests/uji_cq.pl          uji hasil antarmuka CQ
tests/uji_web.pl         uji HTTP, validasi, dan isolasi profil
```

## Status aturan inferensi

| Aturan | Isi | Status |
| --- | --- | --- |
| R1 | Derivasi skill: level dari nilai tertinggi MK pengajar; membedakan dikuasai, belum_lulus, tidak_diketahui | Selesai |
| R2 | Gap per skill wajib: terpenuhi, kurang, belum_lulus, tidak_diketahui | Selesai |
| R3 | Kesiapan: siap, hampir (kurang 1-2), belum | Selesai |
| R4 | Rekomendasi MK: menutup gap, prasyarat lulus, batas SKS; menolak disertai alasan | Selesai |
| R5 | What-if peran lain: ringkasan dan peringkat semua peran, peran paling cocok, perbandingan dua peran | Selesai |
| R6 | Jejak penjelasan R1-R4: terstruktur (fakta, negasi, hasil, sub-penjelasan) dan kalimat | Selesai |

Fakta skill, peran, dan pemetaan di `kb/contoh/` berasal dari Tabel 8, 9, dan 13 proposal. Pertahankan
fixture ini untuk pengujian. Setelah fakta final masuk ke `kb/skill.pl`, `kb/peran.pl`, dan `kb/mengajarkan.pl`,
jalankan mode `final` untuk memakai data tersebut.

## Keputusan desain yang berlaku

- Level skill: A dan AB = 3, B dan BC = 2, C = 1, D = 0, E tidak dihitung. Skala 1 sampai 3, level minimum wajib biasanya 2.
- Prasyarat: minimal nilai D. Level ajar semua pasangan MK-skill = 3.
- Peringkat peran (R5): skill wajib belum terpenuhi paling sedikit, lalu data belum tersedia paling sedikit, lalu skill preferensi terpenuhi paling banyak, lalu id peran. Skill preferensi tidak memengaruhi kesiapan.
- Kesiapan menghitung skill wajib yang kurang, belum lulus, atau tidak diketahui. Siap (semua skill wajib terpenuhi), Hampir (kurang 1 sampai 2 skill wajib), Belum (lebih dari itu).
- Batas SKS: Pasal 51 Peraturan Rektor ITS 33/2025; cadangan: satu angka tetap (20).
- Komputasi Awan: prasyarat Sistem Operasi adalah ASUMSI kelompok (`prasyarat_asumsi/2`), belum dicek.
- Peran Frontend memakai adaptasi ESCO dari dataset v0.2. Level minimum dan kategori merupakan penilaian kelompok yang masih perlu validasi.
- "Belum lulus" (MK diketahui tidak ada di transkrip) berbeda dari "data belum tersedia" (tidak ada informasi).

## Batasan yang diketahui

Hal berikut sengaja belum ditangani dan perlu disebut saat membahas hasil:

- Semester penawaran (ganjil atau genap) tidak dicek di R4. Rekomendasi hanya memeriksa prasyarat, skill yang ditutup, dan batas SKS.
- Skill dengan status `tidak_diketahui` (belum ada MK pengajar di KB) dihitung sebagai belum terpenuhi di R3, tetapi tidak ada MK yang dapat menutupnya. Setelah pemetaan lengkap, kasus ini seharusnya hilang.
- MK yang pernah lulus, termasuk dengan nilai D, tidak direkomendasikan untuk diulang, walaupun skill-nya masih berstatus `kurang`.
- Pemilihan MK bersifat greedy (paling banyak menutup gap, lalu SKS kecil, lalu kode), bukan optimasi penuh atas batas SKS.
- MK semester berjalan belum direpresentasikan; sistem hanya mengenal MK yang sudah lulus.
- Kolom `jenis` (wajib atau pilihan) di `kb/matakuliah.pl` masih `belum_dicek`. IPS M-001 memakai IP Tahap Sarjana 3,14 sebagai pendekatan.
- Peran yang tidak terdaftar: `kesiapan/3` dan `rekomendasi/4` gagal, dan `laporan/2` mencetak pesan, bukan menyatakan siap.

## Sumber data

Setiap berkas memuat komentar sumber dan status fakta: `kutipan`, `penilaian_kelompok`, `asumsi`, `dummy`, atau `belum_dicek`.
Kurikulum: https://akademik.its.ac.id/data_kur.php, prasyarat: https://akademik.its.ac.id/list_prasyarat.php (diakses 22 November 2026).
