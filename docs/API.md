# Integrasi frontend CareerPath-KBE

Backend memakai SWI-Prolog HTTP Server dan JSON. Jalankan dari akar repositori dengan SWI-Prolog 9 atau lebih baru.

```powershell
swipl -q -s app/run.pl -- final 18767
# Jika swipl belum terdaftar di PATH Windows:
& 'C:\Program Files\swipl\bin\swipl.exe' -q -s app/run.pl -- final 18767
```

Base URL lokal adalah `http://127.0.0.1:18767`. Hentikan server lama pada port yang sama sebelum menjalankan perintah.
Server hanya mendengarkan loopback. Frontend bisa dijalankan pada komputer yang sama.
Frontend dan backend yang berjalan di komputer berbeda memerlukan konfigurasi hosting lanjutan.

Mode `final` memuat 29 skill, 4 peran, dan 31 kebutuhan dataset v0.2 bagian Farel.
Mode `contoh` memuat fixture terpisah untuk demo inferensi sebelum pemetaan Raynald tersedia.
Mulai proses baru setiap kali berpindah mode.

## Urutan penggunaan

1. Ambil `GET /api/katalog` untuk mengisi pilihan mata kuliah, nilai, dan target karier.
2. Opsional, ambil `GET /api/contoh` untuk mengisi formulir dari profil fiktif M-001.
3. Kirim profil dan target ke `POST /api/analisis`.
4. Kirim profil yang sama, target, dan kode mata kuliah ke `POST /api/alasan` untuk CQ6.

Profil manual tidak disimpan. Kirim ulang profil untuk setiap analisis atau pencarian alasan.
Jika formulir M-001 disunting, gunakan bentuk profil manual agar edit ikut dihitung.
ID, nama, peran, nilai, kebutuhan, serta hasil inferensi harus berasal dari respons API.

## Permintaan dan respons

Semua respons API berupa JSON UTF-8 dengan `Cache-Control: no-store`.
POST menggunakan `Content-Type: application/json`. Fetch browser mengurus Content-Length.
Batas badan permintaan 64 KiB.

### GET /api/katalog

| Field | Bentuk |
| --- | --- |
| mode | `"final"` atau `"contoh"` |
| sementara | Boolean penanda penggunaan fixture contoh |
| mata_kuliah | Daftar `{kode, nama, sks, semester, jenis}` |
| skill | Daftar `{id, nama, sumber}` |
| peran | Daftar `{id, nama}` |
| nilai | Daftar nilai valid, misalnya `"a"`, `"ab"` |
| kebutuhan | Daftar `{peran, skill, level_minimum, kategori}` |
| pemetaan | Daftar `{kode, skill, level_ajar}` |
| status_kb | `{jumlah_skill, skill_tanpa_pemetaan, catatan}` |

`sementara: false` menunjukkan loader final. Dataset v0.2 masih mengandung penilaian kelompok.
Periksa `status_kb` untuk menampilkan keterbatasan hasil.
Saat ini `pemetaan` kosong dan 29 skill belum memiliki mata kuliah pengajar.

### GET /api/contoh

Mengembalikan `{id, nama, semester, ips, transkrip}`. Setiap baris transkrip memiliki `kode` dan `nilai`.
ID profil contoh adalah `"m001"`. Data ini fiktif.

### POST /api/analisis

Gunakan salah satu bentuk berikut.

```json
{"profil":"m001","target":"backend","target_baru":"frontend"}
```

```json
{
  "semester": 5,
  "ips": 3.14,
  "transkrip": [{"kode":"EF234104","nilai":"AB"}],
  "target": "backend"
}
```

`target_baru` opsional. `profil` tidak dapat digabung dengan `semester`, `ips`, atau `transkrip`.
Semester bilangan bulat positif dan IPS angka 0–4. Transkrip boleh kosong.
Kode dinormalisasi dan harus tersedia di KB. Nilai dinormalisasi menjadi huruf kecil.
Kode duplikat setelah normalisasi ditolak. Nilai E diterima dan dianggap belum lulus oleh aturan.

| Field hasil | Isi |
| --- | --- |
| mode, sementara, target | Konteks hasil |
| skill | CQ1, daftar `{id,nama,status,level,kode_mk,penjelasan,jejak}` |
| gap | CQ2, daftar `{id,nama,status,level,level_minimum,kode_mk,jejak}` untuk kebutuhan wajib |
| kesiapan | CQ3, `{status,jumlah_belum_terpenuhi,penjelasan,jejak}` |
| rekomendasi | CQ4, `{batas_sks,direkomendasikan,ditolak}` |
| perbandingan | CQ5, `{peringkat,paling_cocok}` |
| what_if | `null` atau `{asal,baru,selisih,hanya_baru,hanya_asal}` |

Ringkasan peran dalam peringkat, paling_cocok, asal, dan baru memiliki
`id,nama,status,jumlah_belum_terpenuhi,jumlah_tidak_diketahui,preferensi_terpenuhi,preferensi_total`.
Peringkat sudah diurutkan backend. Selisih what-if adalah jumlah belum terpenuhi target baru dikurangi target asal.
`hanya_baru` dan `hanya_asal` memuat ID skill.
What-if membandingkan target karier menggunakan transkrip yang sama.

Entri rekomendasi mempunyai bentuk CQ6 di bawah, ditambah `sks` dan daftar ID `skill_ditutup`.
Entri ditolak mempunyai bentuk CQ6.

### POST /api/alasan

Tambahkan `kode` mata kuliah pada profil dan target.

```json
{"profil":"m001","target":"backend","kode":"er234402"}
```

Respons memuat `mode,sementara,target,kode,nama,status,alasan,penjelasan,jejak`.
Status keputusan mata kuliah adalah `direkomendasikan`, `ditolak`, atau `tidak_direkomendasikan`.
Daftar alasan kosong jika direkomendasikan. Bentuk alasan yang tersedia adalah
`{kode:"sudah_lulus"}`, `{kode:"tidak_menutup_gap_wajib"}`,
`{kode:"prasyarat_belum_lulus",mata_kuliah:[...kode]}`, dan
`{kode:"melebihi_batas_sks",total_sks:angka,batas_sks:angka}`.

## Status dan jejak

- Skill `dikuasai` memiliki level 0–3. Gap `terpenuhi` berarti level memenuhi minimum.
- Gap `kurang` berarti ada level, tetapi di bawah minimum.
- `belum_lulus` berarti mata kuliah pengajar tersedia, tetapi belum ada kelulusan.
- `tidak_diketahui` berarti pemetaan mata kuliah pengajar belum tersedia.
- `level` dan `kode_mk` bernilai `null` jika tidak tersedia.
- Kesiapan memakai `siap`, `hampir`, atau `belum`. Preferensi hanya memengaruhi peringkat.

Jejak berbentuk `{aturan,kesimpulan,premis}`.
Premis `{jenis:"sub",jejak:{...}}` berisi penjelasan bersarang.
Premis lainnya berbentuk `{jenis:"fakta"|"tidak_ada"|"hasil",isi:"teks term"}`.
Tampilkan teks melalui textContent agar tetap diperlakukan sebagai teks.
ID profil sementara pada jejak hanya berlaku selama permintaan.

Dengan pemetaan saat ini, semua skill di mode final berstatus tidak_diketahui dan rekomendasi kosong.
R5 menempatkan Network & Security pertama berdasarkan jumlah kebutuhan wajib.
Tampilkan keterbatasan ini bersama peringkat karena hasil belum mencerminkan kompetensi mahasiswa.

## CORS dan contoh fetch

Origin frontend yang tersedia secara default adalah `http://localhost:5173`,
`http://127.0.0.1:5173`, `http://localhost:3000`, dan `http://127.0.0.1:3000`.
OPTIONS tersedia di setiap rute API dengan metode dan Content-Type yang sesuai.
API tidak menggunakan cookie. Gunakan fetch tanpa credentials.
Origin tambahan bisa diatur melalui setting bawaan SWI sebelum startup, misalnya untuk port 4200.

```bash
swipl -q -s app/run.pl -g "set_setting(http:cors,['http://localhost:4200'])" -- final 18767
```

```javascript
const base = "http://127.0.0.1:18767";
const response = await fetch(base + "/api/analisis", {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({ profil: "m001", target: "backend" })
});
const data = await response.json();
if (!response.ok) throw new Error(data.error.pesan);
console.log(data.kesiapan, data.rekomendasi);
```

Error berbentuk `{"error":{"kode":"...","pesan":"..."}}`.
Status HTTP 400 untuk JSON tidak valid, 404 jika M-001 tidak tersedia, 405 untuk metode salah,
411 untuk badan tanpa Content-Length atau transfer chunked, 413 jika badan terlalu besar,
415 untuk tipe konten lain, 422 untuk input tidak valid, dan 500 untuk kegagalan internal.

## Verifikasi backend

Jalankan setiap suite pada proses tersendiri agar fixture dan dataset final tetap terpisah.

```bash
swipl -q -g run_tests -t halt tests/uji_api_final.pl
swipl -q -g run_tests -t halt tests/uji_dataset.pl
swipl -q -g run_tests -t halt tests/uji_web.pl
```

Suite API final mencakup katalog dataset, keempat target karier, what-if, CQ6,
profil manual, validasi, preflight CORS, dan header CORS pada respons error.
