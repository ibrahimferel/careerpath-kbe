# CareerPath-KBE: Skill-gap dan Career Path Advisor (IF ITS)

Final Project Rekayasa Sistem Berbasis Pengetahuan (EF234505), topik A4, Opsi A (Knowledge-Based System).
Sistem berbasis aturan di SWI-Prolog: dari transkrip dan peran target, sistem menyimpulkan skill dan level,
gap, status kesiapan (Siap / Hampir / Belum), rekomendasi mata kuliah (memenuhi prasyarat dan batas SKS), dan jejak penjelasan.

Anggota: Raynald Ramadhani Fachriansyah, Ferdian Ardra Hafizhan, Ibrahim Ferel, Afarrel Febryan Ghiffari Putra Andy.

## Cara menjalankan

Prasyarat: SWI-Prolog 9 (`swipl --version`).

```bash
swipl load.pl                                   # memuat seluruh KB, lalu coba query di bawah
swipl -q -g run -t halt tests/cek_konsistensi.pl   # pemeriksaan konsistensi data (harus semua PASS)
```

Contoh query:

```prolog
?- prasyarat_berlaku(ef234502, P).              % prasyarat Keamanan Informasi
?- matakuliah(K, N, SKS, 5, J).                 % mata kuliah semester 5
?- lulus(m001, K, Nilai), nilai_level(Nilai, L).
?- normalisasi_kode('EF4201', K).
```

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
rules/                   aturan R1-R6 (langkah berikutnya)
tests/cek_konsistensi.pl pemeriksaan konsistensi data
```

## Keputusan desain yang berlaku

- Level skill: A dan AB = 3, B dan BC = 2, C = 1, D = 0, E tidak dihitung. Skala 1 sampai 3, level minimum wajib biasanya 2.
- Prasyarat: minimal nilai D. Level ajar semua pasangan MK-skill = 3.
- Kesiapan: Siap (semua skill wajib terpenuhi), Hampir (kurang 1 sampai 2 skill wajib), Belum (lebih dari itu).
- Batas SKS: Pasal 51 Peraturan Rektor ITS 33/2025; cadangan: satu angka tetap (20).
- Komputasi Awan: prasyarat Sistem Operasi adalah ASUMSI kelompok (`prasyarat_asumsi/2`), belum dicek.
- Front-end: data dummy (ditandai) sampai ESCO/O*NET diekstraksi.
- "Belum lulus" (MK diketahui tidak ada di transkrip) berbeda dari "data belum tersedia" (tidak ada informasi).

## Sumber data

Setiap berkas memuat komentar sumber dan status fakta: `kutipan`, `penilaian_kelompok`, `asumsi`, `dummy`, atau `belum_dicek`.
Kurikulum: https://akademik.its.ac.id/data_kur.php, prasyarat: https://akademik.its.ac.id/list_prasyarat.php (diakses 22 November 2026).
