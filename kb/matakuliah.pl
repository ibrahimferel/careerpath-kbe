% kb/matakuliah.pl
% matakuliah(Kode, Nama, SKS, Semester, Jenis).
%   Sumber: https://akademik.its.ac.id/data_kur.php (Kurikulum Sarjana Informatika, diakses 22 November 2026).
%   Status: kutipan langsung dari halaman akademik ITS (transkripsi dari screenshot Ferel).
%   Semester = semester penawaran pada halaman kurikulum. Halaman ini mencantumkan SEMUA mata kuliah yang
%   ditawarkan per semester, termasuk pilihan dan pengayaan.
%   Jenis: umum (kode UG), pengayaan (ditandai 'Pengayaan' di halaman), atau belum_dicek (wajib/pilihan belum
%   dipastikan; halaman ITS tidak membedakannya. Dapat dilengkapi dari halaman delapan laboratorium/RMK).
:- discontiguous matakuliah/5.


% --- Semester 1 ---
matakuliah(ef234103, 'Aljabar Linier', 3, 1, belum_dicek).
matakuliah(ef234101, 'Dasar Pemrograman', 4, 1, belum_dicek).
matakuliah(sm234101, 'Kalkulus 1', 3, 1, belum_dicek).
matakuliah(ef234104, 'Sistem Basis Data', 4, 1, belum_dicek).
matakuliah(ef234102, 'Sistem Digital', 3, 1, belum_dicek).

% --- Semester 2 ---
matakuliah(sm234201, 'Kalkulus 2', 3, 2, belum_dicek).
matakuliah(ef234204, 'Komputasi Numerik', 3, 2, belum_dicek).
matakuliah(ef234203, 'Organisasi Komputer', 3, 2, belum_dicek).
matakuliah(ee234101, 'Pengantar Teknologi Elektro dan Informatika Cerdas', 2, 2, belum_dicek).
matakuliah(ef234202, 'Sistem Operasi', 4, 2, belum_dicek).
matakuliah(ef234201, 'Struktur Data', 4, 2, belum_dicek).

% --- Semester 3 ---
matakuliah(ef234303, 'Jaringan Komputer', 4, 3, belum_dicek).
matakuliah(ek234201, 'Konsep Kecerdasan Artifisial', 3, 3, belum_dicek).
matakuliah(ef234307, 'Konsep Pengembangan Perangkat Lunak', 2, 3, belum_dicek).
matakuliah(ef234305, 'Matematika Diskrit', 3, 3, belum_dicek).
matakuliah(ef234302, 'Pemrograman Berorientasi Objek', 3, 3, belum_dicek).
matakuliah(ef234301, 'Pemrograman Web', 3, 3, belum_dicek).
matakuliah(ef234304, 'Teori Graf', 3, 3, belum_dicek).

% --- Semester 4 ---
matakuliah(ef234404, 'Manajemen Basis Data', 3, 4, belum_dicek).
matakuliah(ef234403, 'Otomata', 2, 4, belum_dicek).
matakuliah(ef234406, 'Pembelajaran Mesin', 3, 4, belum_dicek).
matakuliah(ef234401, 'Pemrograman Jaringan', 3, 4, belum_dicek).
matakuliah(ef234405, 'Perancangan dan Analisis Algoritma', 3, 4, belum_dicek).
matakuliah(er234301, 'Perancangan Perangkat Lunak', 3, 4, belum_dicek).
matakuliah(ef234402, 'Probabilitas dan Statistik', 3, 4, belum_dicek).

% --- Semester 5 ---
matakuliah(ef234518, 'Data Mining', 3, 5, belum_dicek).
matakuliah(ef234504, 'Grafika Komputer', 3, 5, belum_dicek).
matakuliah(ef234507, 'Jaringan Nirkabel', 3, 5, belum_dicek).
matakuliah(ef234502, 'Keamanan Informasi', 3, 5, belum_dicek).
matakuliah(ef234512, 'Manajemen Proyek Perangkat Lunak', 3, 5, belum_dicek).
matakuliah(ef234503, 'Pemodelan dan Simulasi', 3, 5, belum_dicek).
matakuliah(ef234501, 'Pemrograman Berbasis Kerangka Kerja', 3, 5, belum_dicek).
matakuliah(ef234509, 'Pemrograman Kompetitif', 3, 5, belum_dicek).
matakuliah(ef234520, 'Pengantar Pengembangan Game', 3, 5, pengayaan).
matakuliah(ef234519, 'Pengantar Sistem Cerdas', 3, 5, pengayaan).
matakuliah(ef234521, 'Pengantar Teknologi Basis Data', 3, 5, pengayaan).
matakuliah(ef234517, 'Pengolahan Citra dan Visi Komputer', 3, 5, belum_dicek).
matakuliah(ef234515, 'Rekayasa Kebutuhan', 3, 5, belum_dicek).
matakuliah(ef234505, 'Rekayasa Sistem Berbasis Pengetahuan', 3, 5, belum_dicek).
matakuliah(ef234510, 'Riset Operasi', 3, 5, belum_dicek).
matakuliah(ef234513, 'Sistem Enterprise', 3, 5, belum_dicek).
matakuliah(ef234508, 'Sistem Terdistribusi', 3, 5, belum_dicek).
matakuliah(ef234514, 'Tata Kelola Teknologi Informasi', 3, 5, belum_dicek).
matakuliah(ef234511, 'Teknik Pengembangan Game', 3, 5, belum_dicek).
matakuliah(ef234506, 'Teknologi antar Jaringan', 3, 5, belum_dicek).

% --- Semester 6 ---
matakuliah(ug234905, 'Agama Buddha', 2, 6, umum).
matakuliah(ug234904, 'Agama Hindu', 2, 6, umum).
matakuliah(ug234901, 'Agama Islam', 2, 6, umum).
matakuliah(ug234903, 'Agama Katolik', 2, 6, umum).
matakuliah(ug234906, 'Agama Khonghucu', 2, 6, umum).
matakuliah(ug234902, 'Agama Kristen', 2, 6, umum).
matakuliah(ef234612, 'Animasi Komputer dan Pemodelan 3D', 3, 6, belum_dicek).
matakuliah(ef234615, 'Audit Sistem', 3, 6, belum_dicek).
matakuliah(ug234914, 'Bahasa Inggris', 2, 6, umum).
matakuliah(ef234616, 'Basis Data Terdistribusi', 3, 6, belum_dicek).
matakuliah(ef234605, 'Capstone Project', 3, 6, belum_dicek).
matakuliah(ef234619, 'Deep Learning', 3, 6, belum_dicek).
matakuliah(ef234614, 'Desain Pengalaman Pengguna', 3, 6, belum_dicek).
matakuliah(ef234613, 'Game Edukasi dan Simulasi', 3, 6, belum_dicek).
matakuliah(ef234618, 'Game Engine', 3, 6, belum_dicek).
matakuliah(ef234602, 'Interaksi Manusia dan Komputer', 3, 6, belum_dicek).
matakuliah(ef234607, 'Keamanan Aplikasi', 3, 6, belum_dicek).
matakuliah(ef234606, 'Keamanan Jaringan', 3, 6, belum_dicek).
matakuliah(ef234603, 'Kerja Praktik', 4, 6, belum_dicek).
matakuliah(ug234913, 'Kewarganegaraan', 2, 6, umum).
matakuliah(ug234915, 'Kewirausahaan Berbasis Teknologi', 2, 6, umum).
matakuliah(ef234604, 'Komputasi Bergerak', 3, 6, belum_dicek).
matakuliah(ef234625, 'Komputasi Pervasif dan Jaringan Sensor', 3, 6, belum_dicek).
matakuliah(er234402, 'Konstruksi Perangkat Lunak', 3, 6, belum_dicek).
matakuliah(er234503, 'Kualitas Perangkat Lunak', 3, 6, belum_dicek).
matakuliah(ug234917, 'Kuliah Kerja Nyata Tematik', 3, 6, pengayaan).
matakuliah(ef234608, 'Pemrograman Berbasis Antarmuka', 3, 6, belum_dicek).
matakuliah(ef234601, 'Pemrograman Perangkat Bergerak', 3, 6, belum_dicek).
matakuliah(ef234623, 'Pengalaman Industri', 3, 6, belum_dicek).
matakuliah(ef234621, 'Pengantar Logika dan Pemrograman', 3, 6, pengayaan).
matakuliah(ef234620, 'Pengantar Proses Mining', 3, 6, pengayaan).
matakuliah(ef234622, 'Proyek Industri', 4, 6, belum_dicek).
matakuliah(ef234610, 'Simulasi Berbasis Agen', 3, 6, belum_dicek).
matakuliah(ef234609, 'Simulasi Sistem Dinamis', 3, 6, belum_dicek).
matakuliah(ef234617, 'Sistem Informasi Geografis', 3, 6, belum_dicek).
matakuliah(ef234611, 'Teknik Peramalan', 3, 6, belum_dicek).
matakuliah(ek234501, 'Text Mining', 3, 6, belum_dicek).

% --- Semester 7 ---
matakuliah(ef234708, 'Analisis Data Multivariat', 3, 7, belum_dicek).
matakuliah(ug234916, 'Aplikasi Teknologi dan Transformasi Digital', 3, 7, umum).
matakuliah(er234403, 'Arsitektur Perangkat Lunak', 3, 7, belum_dicek).
matakuliah(ug234912, 'Bahasa Indonesia', 2, 7, umum).
matakuliah(ef234712, 'Big Data', 3, 7, belum_dicek).
matakuliah(ef234701, 'Etika Profesi', 2, 7, belum_dicek).
matakuliah(er234505, 'Evolusi Perangkat Lunak', 3, 7, belum_dicek).
matakuliah(ef234705, 'Forensik Digital', 3, 7, belum_dicek).
matakuliah(ef234710, 'Game Cerdas', 3, 7, belum_dicek).
matakuliah(ef234704, 'Komputasi Awan', 3, 7, belum_dicek).
matakuliah(ef234713, 'Komputasi Kuantum', 3, 7, belum_dicek).
matakuliah(ef234722, 'Magang', 6, 7, belum_dicek).
matakuliah(ug234911, 'Pancasila', 2, 7, umum).
matakuliah(ef234707, 'Pemrograman Data Sains Terapan', 3, 7, belum_dicek).
matakuliah(ef234706, 'Pemrograman Pengolahan Sinyal', 3, 7, belum_dicek).
matakuliah(ef234702, 'Proposal Tugas Akhir', 2, 7, belum_dicek).
matakuliah(ef234711, 'Realitas X', 3, 7, belum_dicek).
matakuliah(ef234726, 'Robotika', 3, 7, belum_dicek).
matakuliah(ef234709, 'Simulasi Berorientasi Obyek', 3, 7, belum_dicek).
matakuliah(ef234703, 'Teknologi IoT', 3, 7, belum_dicek).
matakuliah(ef234714, 'Topik Khusus Algoritma dan Pemrograman', 3, 7, belum_dicek).
matakuliah(ef234715, 'Topik Khusus Arsitektur dan Jaringan Komputer', 3, 7, belum_dicek).
matakuliah(ef234716, 'Topik Khusus Grafika, Interaksi dan Game', 3, 7, belum_dicek).
matakuliah(ef234717, 'Topik Khusus Komputasi Berbasis Jaringan', 3, 7, belum_dicek).
matakuliah(ef234718, 'Topik Khusus Komputasi Cerdas dan Visi', 3, 7, belum_dicek).
matakuliah(ef234719, 'Topik Khusus Manajemen Cerdas Informasi', 3, 7, belum_dicek).
matakuliah(ef234720, 'Topik Khusus Pemodelan dan Komputasi Terapan', 3, 7, belum_dicek).
matakuliah(ef234721, 'Topik Khusus Rekayasa Perangkat Lunak', 3, 7, belum_dicek).

% --- Semester 8 ---
matakuliah(ef234801, 'Tugas Akhir', 5, 8, belum_dicek).
