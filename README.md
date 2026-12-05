# CareerPath-KBE: Skill-gap dan Career Path Advisor (IF ITS)

Final Project Rekayasa Sistem Berbasis Pengetahuan (EF234505), topik A4, Opsi A (Knowledge-Based System).
Sistem berbasis aturan di SWI-Prolog: dari transkrip dan peran target, sistem menyimpulkan skill dan level,
gap, status kesiapan (Siap / Hampir / Belum), rekomendasi mata kuliah (memenuhi prasyarat dan batas SKS), dan jejak penjelasan.

Anggota: Raynald Ramadhani Fachriansyah, Ferdian Ardra Hafizhan, Ibrahim Ferel, Afarrel Febryan Ghiffari Putra Andy.

## Cara menjalankan

Prasyarat: SWI-Prolog 9 (`swipl --version`).

```bash
swipl load.pl                                      # memuat KB final + aturan, lalu coba query di bawah
swipl load_contoh.pl                               # memuat juga fakta contoh sementara (skill, peran, pemetaan)
swipl -q -g run -t halt tests/cek_konsistensi.pl   # konsistensi data kurikulum, prasyarat, transkrip
swipl -q -g run -t halt tests/uji_aturan.pl        # uji aturan R1-R4 terhadap hitungan manual (semua harus PASS)
swipl -q -g run -t halt tests/uji_r5_r6.pl         # uji aturan R5 (what-if) dan R6 (jejak penjelasan)
```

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
kb/schema.pl             ringkasan skema fakta dan konvensi (BACA DULU)
kb/matakuliah.pl         111 mata kuliah (kurikulum IF ITS)          [Ferel]
kb/prasyarat.pl          51 prasyarat kutipan + 1 asumsi             [Ferel]
kb/nilai.pl              skala nilai dan konversi ke level skill     [Ferel]
kb/batas_sks.pl          batas SKS (Pasal 51 dan opsi satu angka)    [Ferel]
kb/transkrip/m001.pl     transkrip fiktif M-001                      [Ferel]
kb/skill.pl              skill (kosong, diisi)                       [Farel]
kb/peran.pl              peran dan kebutuhan skill (kosong, diisi)   [Farel]
kb/mengajarkan.pl        pemetaan MK ke skill (kosong, diisi)        [Raynald]
rules/rules.pl           aturan R1-R4 (skill, gap, kesiapan, rekomendasi) [Ferel]; R5 (what-if) dan R6 (penjelasan) [Raynald]
kb/contoh/               fakta CONTOH sementara untuk menguji aturan (bukan data final)
load_contoh.pl           memuat KB + fakta contoh
tests/cek_konsistensi.pl pemeriksaan konsistensi data
tests/uji_aturan.pl      uji aturan R1-R4
tests/uji_r5_r6.pl       uji aturan R5-R6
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

Fakta skill, peran, dan pemetaan di `kb/contoh/` hanya contoh dari Tabel 8, 9, dan 13 proposal. Saat data final masuk ke
`kb/skill.pl`, `kb/peran.pl`, dan `kb/mengajarkan.pl`, hapus `kb/contoh/` dan `load_contoh.pl` (atau pindahkan data contoh ke tes).

## Keputusan desain yang berlaku

- Level skill: A dan AB = 3, B dan BC = 2, C = 1, D = 0, E tidak dihitung. Skala 1 sampai 3, level minimum wajib biasanya 2.
- Prasyarat: minimal nilai D. Level ajar semua pasangan MK-skill = 3.
- Peringkat peran (R5): skill wajib belum terpenuhi paling sedikit, lalu data belum tersedia paling sedikit, lalu skill preferensi terpenuhi paling banyak, lalu id peran. Skill preferensi tidak memengaruhi kesiapan.
- Kesiapan menghitung skill wajib yang kurang, belum lulus, atau tidak diketahui. Siap (semua skill wajib terpenuhi), Hampir (kurang 1 sampai 2 skill wajib), Belum (lebih dari itu).
- Batas SKS: Pasal 51 Peraturan Rektor ITS 33/2025; cadangan: satu angka tetap (20).
- Komputasi Awan: prasyarat Sistem Operasi adalah ASUMSI kelompok (`prasyarat_asumsi/2`), belum dicek.
- Front-end: data dummy (ditandai) sampai ESCO/O*NET diekstraksi.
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
