% kb/mengajarkan.pl   (PENANGGUNG JAWAB: Raynald)
% mengajarkan(KodeMK, IdSkill, LevelAjar).
%   Keputusan: LevelAjar selalu 3 (kedalaman penuh), sehingga level mahasiswa hanya ditentukan nilai.
%   Sumber: Module Handbook Bachelor of Informatics Program ITS (bagian "Content (Materi Pembelajaran)").
%   Status: DRAF penilaian kelompok, belum divalidasi. Pemetaan mengikuti isi materi di Handbook.
%   Tanda [nama] berarti MK tidak punya deskripsi di Handbook, jadi pemetaan hanya berdasar nama MK.
%   Prasyarat tidak diambil dari Handbook (ada salah ketik di sana); acuannya kb/prasyarat.pl.
:- multifile mengajarkan/3.
:- dynamic mengajarkan/3.

% --- Basis data: sql, desain_basis_data, database_tuning ---
mengajarkan(ef234104, sql,                3).   % Sistem Basis Data: SQL, aljabar relasional
mengajarkan(ef234104, desain_basis_data,  3).   % pemodelan basis data, normalisasi
mengajarkan(ef234404, sql,                3).   % Manajemen Basis Data: query
mengajarkan(ef234404, desain_basis_data,  3).   % data modeling
mengajarkan(ef234404, database_tuning,    3).   % indexing, query optimization, database tuning

% --- Pemrograman dasar dan rekayasa perangkat lunak ---
mengajarkan(ef234101, algo_ds,            3).   % Dasar Pemrograman: fungsi, loop, pointer
mengajarkan(ef234201, algo_ds,            3).   % Struktur Data: stack, queue, tree, sorting, hash table
mengajarkan(ef234405, algo_ds,            3).   % Perancangan dan Analisis Algoritma
mengajarkan(ef234302, oop,                3).   % PBO: kelas, pewarisan, polimorfisme
mengajarkan(ef234302, debugging_logging,  3).   % debugging, exception
mengajarkan(er234301, arsitektur_api,     3).   % Perancangan PL: konsep arsitektur, desain antarmuka
mengajarkan(er234403, arsitektur_api,     3).   % Arsitektur PL: pola dan taktik arsitektural
mengajarkan(ef234301, arsitektur_api,     3).   % Pemrograman Web: front end dan back end, Ajax
mengajarkan(er234402, pengujian,          3).   % Konstruksi PL: unit testing
mengajarkan(er234503, pengujian,          3).   % Kualitas PL: verifikasi dan validasi
mengajarkan(er234402, version_control,    3).   % Konstruksi PL: Git, code review

% --- Keamanan aplikasi dan informasi ---
mengajarkan(ef234607, keamanan_aplikasi,  3).   % Keamanan Aplikasi: buffer overflow, DevSecOps
mengajarkan(ef234705, keamanan_aplikasi,  3).   % Forensik Digital: web security, secure software engineering
mengajarkan(ef234502, keamanan_informasi, 3).   % [nama] Keamanan Informasi
mengajarkan(ef234607, keamanan_informasi, 3).   % user authentication

% --- Jaringan dan keamanan jaringan ---
mengajarkan(ef234303, topologi_jaringan,  3).   % Jaringan Komputer: LAN, alokasi sumber daya
mengajarkan(ef234506, topologi_jaringan,  3).   % Teknologi antar Jaringan: VLAN, IPv6
mengajarkan(ef234303, switch_routing,     3).   % routing dan forwarding
mengajarkan(ef234506, switch_routing,     3).   % STP, VLAN, RIP, OSPF, EIGRP, BGP
mengajarkan(ef234606, keamanan_jaringan,  3).   % Keamanan Jaringan: IDS, honeypot, keamanan Wi-Fi
mengajarkan(ef234606, soc,                3).   % IDS dan logging (Sysmon, Auditd, Syslog)
mengajarkan(ef234606, debugging_logging,  3).   % logging
mengajarkan(ef234506, operasi_jaringan,   3).   % konfigurasi dan VPN
mengajarkan(ef234507, operasi_jaringan,   3).   % Jaringan Nirkabel

% --- Data dan machine learning ---
mengajarkan(ef234406, ml_terawasi,        3).   % Pembelajaran Mesin: klasifikasi terawasi
mengajarkan(ef234406, evaluasi_model,     3).
mengajarkan(ef234518, ml_terawasi,        3).   % Data Mining: klasifikasi
mengajarkan(ef234518, evaluasi_model,     3).   % kelas tidak seimbang
mengajarkan(ef234518, persiapan_data,     3).   % EDA, preprocessing
mengajarkan(ef234619, ml_terawasi,        3).   % Deep Learning
mengajarkan(ef234708, persiapan_data,     3).   % Analisis Data Multivariat: EDA
mengajarkan(ef234712, pengumpulan_data,   3).   % Big Data: pemrosesan data skala besar, data stream
mengajarkan(ef234703, pengumpulan_data,   3).   % Teknologi IoT: data stream processing

% --- Front-end ---
mengajarkan(ef234301, html_css,           3).   % Pemrograman Web: HTML, CSS
mengajarkan(ef234301, javascript,         3).   % JavaScript, Ajax
mengajarkan(ef234301, standar_web,        3).   % teknologi web
mengajarkan(ef234301, konsumsi_api,       3).   % Ajax, front end dan back end
mengajarkan(ef234601, konsumsi_api,       3).   % Pemrograman Perangkat Bergerak: request ke internet
mengajarkan(ef234614, ui_ux,              3).   % Desain Pengalaman Pengguna: UI/UX, Figma
mengajarkan(ef234602, ui_ux,              3).   % Interaksi Manusia dan Komputer

% Skill yang SENGAJA belum punya MK pengajar (tidak ada materi yang sesuai di Handbook),
% sehingga berstatus tidak_diketahui: deployment_model, data_warehouse, business_intelligence, uji_keamanan.
% MK tanpa deskripsi Handbook yang perlu dicek: EF234502, EF234503, EF234505, EF234704 (Komputasi Awan),
% EF234707, EF234519, EF234521, EF234620, EK234501.
