% kb/contoh/contoh_sementara.pl
% FAKTA CONTOH SEMENTARA untuk menguji aturan R1-R4. Bukan data final.
% Sumber: Tabel 8, 9, dan 13 proposal (draf pemetaan Raynald dan draf kebutuhan peran Farel).
% Status: contoh_sementara (penilaian kelompok, belum divalidasi). Dimuat hanya lewat load_contoh.pl dan tests/,
% TIDAK dimuat oleh load.pl. Hapus atau ganti saat data final dari Farel dan Raynald masuk.
% Level minimum semua 2 (keputusan: level minimum wajib pada umumnya 2); level ajar semua 3.

:- multifile skill/3, peran/2, membutuhkan/4, mengajarkan/3.
:- dynamic skill/3, peran/2, membutuhkan/4, mengajarkan/3.

% --- skill ---
skill(sql,                'SQL dan akses basis data',          contoh_sementara).
skill(algo_ds,            'Algoritma dan struktur data',       contoh_sementara).
skill(oop,                'Pemrograman berorientasi objek',    contoh_sementara).
skill(arsitektur_api,     'Desain arsitektur dan API',         contoh_sementara).
skill(pengujian,          'Pengujian perangkat lunak',         contoh_sementara).
skill(keamanan_aplikasi,  'Keamanan aplikasi',                 contoh_sementara).
skill(ml_terawasi,        'Pemodelan machine learning',        contoh_sementara).
skill(evaluasi_model,     'Evaluasi model',                    contoh_sementara).
skill(pengumpulan_data,   'Pengumpulan dan validasi data',     contoh_sementara).
skill(persiapan_data,     'Persiapan dan pembersihan data',    contoh_sementara).

% --- peran dan kebutuhan skill (Tabel 9) ---
peran(backend, 'Backend Developer').
membutuhkan(backend, sql,               2, wajib).
membutuhkan(backend, algo_ds,           2, wajib).
membutuhkan(backend, oop,               2, wajib).
membutuhkan(backend, arsitektur_api,    2, wajib).
membutuhkan(backend, pengujian,         2, wajib).
membutuhkan(backend, keamanan_aplikasi, 2, wajib).

peran(data_ml, 'Data/ML Engineer').
membutuhkan(data_ml, pengumpulan_data,  2, wajib).
membutuhkan(data_ml, persiapan_data,    2, wajib).
membutuhkan(data_ml, ml_terawasi,       2, wajib).
membutuhkan(data_ml, evaluasi_model,    2, wajib).
membutuhkan(data_ml, sql,               2, wajib).

% --- pemetaan MK ke skill (Tabel 8 dan 13) ---
mengajarkan(ef234104, sql,               3).
mengajarkan(ef234404, sql,               3).
mengajarkan(ef234201, algo_ds,           3).
mengajarkan(ef234101, algo_ds,           3).
mengajarkan(ef234302, oop,               3).
mengajarkan(ef234406, ml_terawasi,       3).
mengajarkan(ef234406, evaluasi_model,    3).
mengajarkan(ef234607, keamanan_aplikasi, 3).
mengajarkan(er234402, pengujian,         3).
mengajarkan(er234503, pengujian,         3).
% Sengaja TIDAK ada MK pengajar untuk arsitektur_api, pengumpulan_data, persiapan_data:
% menghasilkan status "tidak_diketahui" (data belum tersedia).
