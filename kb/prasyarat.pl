% kb/prasyarat.pl
% prasyarat(MK, MKPrasyarat).  MK hanya boleh diambil jika MKPrasyarat sudah lulus dengan nilai minimal D.
%   Sumber: https://akademik.its.ac.id/list_prasyarat.php (diakses 22 November 2026).
%   Status: kutipan langsung (transkripsi dari screenshot Ferel). Kode pada halaman ini berformat lama
%   (EF4201); di sini sudah dinormalisasi ke format kurikulum (EF234201) lewat src/kode.pl.
%   Daftar hanya memuat mata kuliah yang tampil di halaman prasyarat. MK yang tidak tampil BUKAN berarti
%   pasti tanpa prasyarat (lihat prasyarat_asumsi/2 di bawah).
:- discontiguous prasyarat/2.
:- discontiguous prasyarat_asumsi/2.

% Nilai minimal pada seluruh prasyarat di halaman ITS: D.
nilai_minimal_prasyarat(d).

% --- Prasyarat mata kuliah semester 2 ---
prasyarat(ef234201, ef234101).   % EF4201 Struktur Data <- EF4101 Dasar Pemrograman
prasyarat(ef234202, ef234102).   % EF4202 Sistem Operasi <- EF4102 Sistem Digital
prasyarat(ef234203, ef234102).   % EF4203 Organisasi Komputer <- EF4102 Sistem Digital
prasyarat(ef234204, ef234103).   % EF4204 Komputasi Numerik <- EF4103 Aljabar Linier

% --- Prasyarat mata kuliah semester 3 ---
prasyarat(ef234301, ef234104).   % EF4301 Pemrograman Web <- EF4104 Sistem Basis Data
prasyarat(ef234302, ef234201).   % EF4302 Pemrograman Berorientasi Objek <- EF4201 Struktur Data
prasyarat(ef234303, ef234202).   % EF4303 Jaringan Komputer <- EF4202 Sistem Operasi
prasyarat(ef234304, sm234201).   % EF4304 Teori Graf <- SM4201 Kalkulus 2
prasyarat(ef234305, sm234201).   % EF4305 Matematika Diskrit <- SM4201 Kalkulus 2
prasyarat(ek234201, ef234201).   % EK4201 Konsep Kecerdasan Artifisial <- EF4201 Struktur Data

% --- Prasyarat mata kuliah semester 4 ---
prasyarat(ef234401, ef234303).   % EF4401 Pemrograman Jaringan <- EF4303 Jaringan Komputer
prasyarat(ef234402, ef234305).   % EF4402 Probabilitas dan Statistik <- EF4305 Matematika Diskrit
prasyarat(ef234403, sm234201).   % EF4403 Otomata <- SM4201 Kalkulus 2
prasyarat(ef234404, ef234104).   % EF4404 Manajemen Basis Data <- EF4104 Sistem Basis Data
prasyarat(ef234405, ef234201).   % EF4405 Perancangan dan Analisis Algoritma <- EF4201 Struktur Data
prasyarat(ef234406, ek234201).   % EF4406 Pembelajaran Mesin <- EK4201 Konsep Kecerdasan Artifisial
prasyarat(er234301, ef234307).   % ER4301 Perancangan Perangkat Lunak <- EF4307 Konsep Pengembangan Perangkat Lunak

% --- Prasyarat mata kuliah semester 5 ---
prasyarat(ef234501, ef234302).   % EF4501 Pemrograman Berbasis Kerangka Kerja <- EF4302 Pemrograman Berorientasi Objek
prasyarat(ef234502, ef234303).   % EF4502 Keamanan Informasi <- EF4303 Jaringan Komputer
prasyarat(ef234503, ef234402).   % EF4503 Pemodelan dan Simulasi <- EF4402 Probabilitas dan Statistik
prasyarat(ef234504, ef234302).   % EF4504 Grafika Komputer <- EF4302 Pemrograman Berorientasi Objek
prasyarat(ef234505, ef234404).   % EF4505 Rekayasa Sistem Berbasis Pengetahuan <- EF4404 Manajemen Basis Data
prasyarat(ef234506, ef234303).   % EF4506 Teknologi antar Jaringan <- EF4303 Jaringan Komputer
prasyarat(ef234507, ef234303).   % EF4507 Jaringan Nirkabel <- EF4303 Jaringan Komputer
prasyarat(ef234513, ef234404).   % EF4513 Sistem Enterprise <- EF4404 Manajemen Basis Data
prasyarat(ef234514, ef234404).   % EF4514 Tata Kelola Teknologi Informasi <- EF4404 Manajemen Basis Data
prasyarat(ef234517, ef234406).   % EF4517 Pengolahan Citra dan Visi Komputer <- EF4406 Pembelajaran Mesin
prasyarat(ef234518, ef234406).   % EF4518 Data Mining <- EF4406 Pembelajaran Mesin

% --- Prasyarat mata kuliah semester 6 ---
prasyarat(ef234601, ef234302).   % EF4601 Pemrograman Perangkat Bergerak <- EF4302 Pemrograman Berorientasi Objek
prasyarat(ef234602, ef234302).   % EF4602 Interaksi Manusia dan Komputer <- EF4302 Pemrograman Berorientasi Objek
prasyarat(ef234604, ef234303).   % EF4604 Komputasi Bergerak <- EF4303 Jaringan Komputer
prasyarat(ef234606, ef234303).   % EF4606 Keamanan Jaringan <- EF4303 Jaringan Komputer
prasyarat(ef234607, ef234202).   % EF4607 Keamanan Aplikasi <- EF4202 Sistem Operasi
prasyarat(ef234607, ef234203).   % EF4607 Keamanan Aplikasi <- EF4203 Organisasi Komputer
prasyarat(ef234608, ef234301).   % EF4608 Pemrograman Berbasis Antarmuka <- EF4301 Pemrograman Web
prasyarat(ef234609, ef234503).   % EF4609 Simulasi Sistem Dinamis <- EF4503 Pemodelan dan Simulasi
prasyarat(ef234610, ef234503).   % EF4610 Simulasi Berbasis Agen <- EF4503 Pemodelan dan Simulasi
prasyarat(ef234615, ef234404).   % EF4615 Audit Sistem <- EF4404 Manajemen Basis Data
prasyarat(ef234616, ef234404).   % EF4616 Basis Data Terdistribusi <- EF4404 Manajemen Basis Data
prasyarat(ef234619, ef234406).   % EF4619 Deep Learning <- EF4406 Pembelajaran Mesin
prasyarat(ef234625, ef234303).   % EF4625 Komputasi Pervasif dan Jaringan Sensor <- EF4303 Jaringan Komputer
prasyarat(er234402, er234301).   % ER4402 Konstruksi Perangkat Lunak <- ER4301 Perancangan Perangkat Lunak
prasyarat(er234503, er234301).   % ER4503 Kualitas Perangkat Lunak <- ER4301 Perancangan Perangkat Lunak

% --- Prasyarat mata kuliah semester 7 ---
prasyarat(ef234705, ef234401).   % EF4705 Forensik Digital <- EF4401 Pemrograman Jaringan
prasyarat(ef234706, ef234405).   % EF4706 Pemrograman Pengolahan Sinyal <- EF4405 Perancangan dan Analisis Algoritma
prasyarat(ef234708, ef234402).   % EF4708 Analisis Data Multivariat <- EF4402 Probabilitas dan Statistik
prasyarat(ef234709, ef234503).   % EF4709 Simulasi Berorientasi Obyek <- EF4503 Pemodelan dan Simulasi
prasyarat(ef234711, ef234504).   % EF4711 Realitas X <- EF4504 Grafika Komputer
prasyarat(ef234712, ef234404).   % EF4712 Big Data <- EF4404 Manajemen Basis Data
prasyarat(er234403, er234301).   % ER4403 Arsitektur Perangkat Lunak <- ER4301 Perancangan Perangkat Lunak
prasyarat(er234505, er234301).   % ER4505 Evolusi Perangkat Lunak <- ER4301 Perancangan Perangkat Lunak

% --- Asumsi kelompok (BUKAN kutipan) ---
% Komputasi Awan (EF234704) tidak tampil di halaman prasyarat ITS. Untuk simulasi di brief (Komputasi Awan
% ditolak karena Sistem Operasi belum lulus) kelompok menganggap prasyaratnya Sistem Operasi.
% STATUS: asumsi kelompok, belum dicek ke dosen wali atau koordinator RMK.
prasyarat_asumsi(ef234704, ef234202).

% Prasyarat yang berlaku bagi sistem = kutipan ITS + asumsi kelompok.
prasyarat_berlaku(MK, Pra) :- prasyarat(MK, Pra).
prasyarat_berlaku(MK, Pra) :- prasyarat_asumsi(MK, Pra).

% Status fakta prasyarat, dipakai untuk penjelasan (R6).
status_prasyarat(MK, Pra, kutipan)  :- prasyarat(MK, Pra).
status_prasyarat(MK, Pra, asumsi)   :- prasyarat_asumsi(MK, Pra).
