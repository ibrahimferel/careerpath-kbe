# CareerPath-KBE: Penjelasan Aplikasi

Skill-gap dan Career Path Advisor untuk mahasiswa Informatika ITS.
Final Project Rekayasa Sistem Berbasis Pengetahuan (EF234505), topik A4, Opsi A (Knowledge-Based System).

## 1. Apa yang dilakukan aplikasi

Mahasiswa memasukkan transkrip (semester, IP, daftar mata kuliah dan nilai) lalu memilih peran karier target.
Sistem menyimpulkan:

1. **Skill dan level** yang sudah dikuasai, diturunkan dari nilai mata kuliah.
2. **Gap**: skill wajib peran yang belum terpenuhi.
3. **Status kesiapan**: siap, hampir, atau belum.
4. **Rekomendasi mata kuliah** yang menutup gap, dengan syarat prasyarat lulus dan batas SKS tidak terlampaui.
5. **Perbandingan peran** (what-if): hitung ulang untuk peran lain.
6. **Jejak penjelasan**: setiap kesimpulan dapat ditelusuri ke aturan dan fakta yang dipakai.

Sistem ini berbasis aturan, bukan prediksi statistik. Semua keputusan bersandar pada fakta kurikulum dan standar
kompetensi yang bisa diperiksa.

Empat peran dalam proposal: Backend Developer, Data/ML Engineer, Front-end Developer, dan Jaringan/Keamanan.

## 2. Arsitektur

```
Browser (Next.js, port 3000)
   │  /api/*  (rewrite proxy)
   ▼
Server HTTP SWI-Prolog (port 8080)   app/run.pl, app/server.pl
   │
   ├─ app/cq.pl        lapisan query CQ1 sampai CQ6
   ├─ rules/rules.pl   aturan R1 sampai R6
   └─ kb/*.pl          basis fakta
```

- **Frontend** hanya menampilkan dan mengirim data. Tidak ada logika inferensi di frontend.
- **Backend** SWI-Prolog adalah inference engine. Fakta profil manual berlaku di satu permintaan lalu dibuang.
- Pembacaan PDF transkrip dilakukan di browser (pdf.js), jadi berkas tidak diunggah ke server.

## 3. Alur inferensi

```
lulus/3 ──R1──▶ status skill ──R2──▶ gap ──R3──▶ kesiapan ──R4──▶ rekomendasi MK
                                                    │
                                          R5: ulangi untuk peran lain
                                          R6: susun jejak penjelasan
```

| Aturan | Fungsi |
| --- | --- |
| **R1** | Turunkan level skill dari nilai. Level = min(level nilai, level ajar MK). Dipakai nilai tertinggi di antara MK pengajar. |
| **R2** | Bandingkan level mahasiswa dengan level minimum tiap skill wajib peran. |
| **R3** | Hitung kesiapan: 0 gap = siap, 1–2 gap = hampir, lebih dari 2 = belum. |
| **R4** | Pilih MK yang menutup gap, lolos prasyarat, dan muat dalam batas SKS. MK yang ditolak disertai alasan. |
| **R5** | What-if: ulangi R1–R4 untuk peran lain, lalu urutkan peran dari yang paling cocok. |
| **R6** | Jejak penjelasan berbentuk pohon: `fakta`, `tidak_ada`, `hasil`, dan `sub`. |

### Status skill (hasil R1)

| Status | Arti |
| --- | --- |
| `dikuasai(Level, MK)` | Skill dikuasai pada level 0–3, dari MK asal level tersebut. |
| `belum_lulus` | Ada MK pengajar skill ini, tetapi tidak ada yang lulus. |
| `tidak_diketahui` | Tidak ada MK pengajar di KB (data belum tersedia, asumsi dunia terbuka). |

### Konversi nilai ke level

| Nilai | Level |
| --- | --- |
| A, AB | 3 |
| B, BC | 2 |
| C | 1 |
| D | 0 (cukup untuk prasyarat, tidak menghasilkan level) |
| E | tidak dihitung |

### Batas SKS (Pasal 51)

| Kondisi | Batas |
| --- | --- |
| Semester 1–2 | 20 SKS |
| Semester 3 ke atas, IPS di bawah 2,50 | 18 SKS |
| IPS 2,50 sampai di bawah 3,00 | 20 SKS |
| IPS 3,00 sampai di bawah 3,50 | 22 SKS |
| IPS 3,50 ke atas | 24 SKS |

## 4. Struktur folder

```
careerpath-kbe/
├─ kb/                      basis fakta
│  ├─ matakuliah.pl         111 mata kuliah (kode, nama, SKS, semester, jenis)
│  ├─ prasyarat.pl          prasyarat antar mata kuliah
│  ├─ batas_sks.pl          batas SKS per semester dan IPS
│  ├─ nilai.pl              konversi nilai huruf ke level
│  ├─ skill.pl              29 skill
│  ├─ peran.pl              4 peran dan 31 kebutuhan skill
│  ├─ mengajarkan.pl        pemetaan MK ke skill (masih kosong)
│  ├─ transkrip/m001.pl     transkrip fiktif M-001
│  ├─ contoh/               fixture sementara untuk mode contoh
│  └─ sumber/careerpath_v0_2/   CSV sumber (SKKNI, ESCO, BSSN)
├─ rules/rules.pl           aturan R1 sampai R6
├─ src/                     pemuat dasar dan normalisasi kode MK
├─ app/                     server HTTP (server.pl, run.pl) dan query CQ (cq.pl)
├─ tests/                   pengujian aturan, data, API, dan web
├─ docs/                    API.md dan dokumen ini
├─ dokumen/Proposal.docx    proposal
├─ frontend/                antarmuka Next.js
├─ load.pl                  memuat KB final
└─ load_contoh.pl           memuat KB contoh
```

### Frontend

```
frontend/src/
├─ app/                 layout, halaman, dan globals.css (token warna dan tema)
├─ App.tsx              memuat katalog, menyimpan hasil, menyusun halaman
├─ components/
│  ├─ navbar.tsx            navigasi pil di bagian atas
│  ├─ hero-intro.tsx        judul dan penjelasan singkat
│  ├─ analyzer-form.tsx     formulir profil, transkrip, dan unggah PDF
│  ├─ results/              ringkasan, gap skill, rekomendasi, perbandingan, cek MK
│  ├─ kit/                  komponen bersama (tema, status, level, jejak aturan)
│  ├─ rules-section.tsx     penjelasan aturan R1–R6
│  └─ LightRays.tsx         efek cahaya latar (React Bits)
└─ lib/
   ├─ api.ts                pemanggilan REST API
   ├─ transkrip-pdf.ts      pembacaan transkrip PDF myITS
   ├─ format.ts             label dan normalisasi kode
   └─ types.ts              tipe data
```

## 5. REST API

| Rute | Fungsi |
| --- | --- |
| `GET /api/katalog` | Mata kuliah, skill, peran, dan nilai dari KB. |
| `GET /api/contoh` | Profil fiktif M-001. |
| `POST /api/analisis` | Analisis lengkap: skill, gap, kesiapan, rekomendasi, perbandingan. |
| `POST /api/alasan` | Keputusan dan alasan untuk satu mata kuliah beserta jejaknya. |

Detail bentuk JSON, kode error, dan CORS ada di [API.md](API.md).

## 6. Fitur antarmuka

- Isi transkrip manual, **unggah PDF** dari myITS, tempel teks, atau muat contoh M-001.
- Untuk PDF, semester dan IP (IP Tahap Sarjana) terisi otomatis. Periksa lagi sebelum analisis.
- Hasil dalam lima tab: Gap skill, Mata kuliah, Perbandingan peran, Semua skill, Periksa mata kuliah.
- Tombol **Jejak aturan** membuka pohon penjelasan: fakta yang dipakai, data yang tidak ditemukan, dan hasil antara.
- Mode terang dan gelap. Tampilan gelap memakai cahaya biru dan hijau.

## 7. Menjalankan

Server Prolog dan frontend dijalankan di dua terminal.

```bash
# Terminal 1: server Prolog (mode contoh)
cd careerpath-kbe
swipl -q -s app/run.pl -- contoh 8080

# Terminal 2: frontend
cd careerpath-kbe/frontend
npm install
npm run dev
```

Buka http://127.0.0.1:3000. Jika port Prolog berbeda, jalankan frontend dengan
`CAREERPATH_API=http://127.0.0.1:PORT npm run dev`.

Mode `contoh` memuat fixture sementara. Mode `final` memuat `load.pl`, tetapi pemetaan mata kuliah ke skill
belum tersedia, sehingga semua skill berstatus `tidak_diketahui`.

Pengujian:

```bash
swipl -q -g run -t halt tests/uji_aturan.pl
swipl -q -g run_tests -t halt tests/uji_dataset.pl
swipl -q -g run_tests -t halt tests/uji_api_final.pl
swipl -q -g run_tests -t halt tests/uji_web.pl
```

## 8. Status dan yang belum lengkap

| Bagian | Status |
| --- | --- |
| Kurikulum (111 MK), prasyarat, batas SKS, konversi nilai | Ada |
| 29 skill, 4 peran, 31 kebutuhan skill | Ada, level minimum adalah usulan kelompok |
| Aturan R1–R6 dan API | Ada dan teruji |
| `kb/mengajarkan.pl` (pemetaan MK ke skill) | **Kosong** |
| Peran Front-end dan Jaringan/Keamanan di mode contoh | **Belum ada**, mode contoh hanya Backend dan Data/ML |
| Level ajar per MK | Disepakati sementara level 3 untuk semua |
| Deskripsi MK semester 5 (EF234502, EF234503, EF234505) | Belum dicek di Handbook |
| Verifikasi unit SKKNI dan BSSN ke dokumen asli | Belum |
| Profil uji fiktif | 1 dari target 12–15 |

Langkah berikutnya: isi `kb/mengajarkan.pl` untuk empat peran, lalu jalankan frontend pada mode `final`
supaya keempat peran muncul.
