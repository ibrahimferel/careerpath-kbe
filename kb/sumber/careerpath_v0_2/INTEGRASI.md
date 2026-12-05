# Integrasi dataset v0.2

Data berasal dari ZIP yang diberikan pengguna, `careerpath_skill_dataset_csv_v0_2.zip`.
Seluruh CSV dan README sumber dipertahankan di folder ini. Isi sumber dipakai sebagai data.

`skill_master.csv` mengisi 29 fakta `skill/3`. `roles.csv` dan `role_requirements.csv`
mengisi 4 fakta `peran/2` dan 31 fakta `membutuhkan/4`.
ID yang sudah digunakan aturan contoh tetap dipertahankan.
`skill_role_flat.csv` diperiksa konsistensinya terhadap pasangan peran dan skill beserta level dan kategori.
Referensi skill dan peran, keunikan ID, level 1–3, serta kategori wajib/preferensi telah diperiksa.

Argumen sumber pada `skill/3` memakai `penilaian_kelompok`, sesuai status data pada CSV.
Kode sumber, unit, URL, status verifikasi, dan catatan pemetaan tersedia pada CSV asli,
dengan kode sumber dan unit juga dicantumkan di komentar fakta.
Pemetaan Javascript menjadi kebutuhan wajib dan konsumsi API merupakan adaptasi kelompok.
Hubungan ESCO essential/optional tidak otomatis menentukan kategori kebutuhan CareerPath.
Unit SKKNI/BSSN belum diverifikasi ulang terhadap dokumen eksternal pada pekerjaan ini.

## Pemeriksaan R1–R6

- R1 mendukung seluruh ID skill baru dan menghasilkan tidak_diketahui jika belum ada mata kuliah pengajar.
- R2 dan R3 menggunakan kebutuhan wajib. Level 2 pada CSV sesuai skala aturan.
- R4 menggunakan pemetaan mata kuliah untuk mencari penutup gap. ZIP ini tidak menyediakan pemetaan tersebut.
- R5 sudah mendukung preferensi dan empat peran secara dinamis. Preferensi tidak memengaruhi kesiapan.
- R6 menghasilkan jejak serta kalimat untuk skill baru melalui nama di KB.

Tidak diperlukan perubahan logika R1–R6 untuk mengimpor dataset ini.
Dengan pemetaan kosong, seluruh kebutuhan wajib belum diketahui. Hasil M-001 pada mode final
adalah belum untuk semua peran, dengan jumlah kebutuhan wajib 6 untuk Backend,
5 untuk Data/ML, 4 untuk Network & Security, dan 5 untuk Frontend.
Network & Security menduduki peringkat pertama menurut mekanisme jumlah gap pada R5.
Hasil tersebut dipengaruhi kelengkapan KB dan belum dapat ditafsirkan sebagai kecocokan mahasiswa.
R4 menghasilkan daftar rekomendasi kosong sampai pemetaan Raynald tersedia.

Gunakan proses Prolog baru dengan `load.pl` untuk dataset ini.
`load_contoh.pl` tetap memakai fixture contoh tersendiri untuk mempertahankan pengujian lama.

## Pengujian

Jalankan dari akar repo.

```bash
swipl -q -g run_tests -t halt tests/uji_dataset.pl
```

Pengujian membandingkan seluruh fakta hasil impor dengan CSV dan menguji perilaku R1–R6
tanpa pemetaan serta dengan pemetaan uji yang terisolasi dalam snapshot.
