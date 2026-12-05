% kb/peran.pl (bagian Farel)
% Dataset careerpath_skill_dataset_csv_v0_2.zip, roles.csv dan role_requirements.csv.
% Status dan alasan lengkap di kb/sumber/careerpath_v0_2/.
% Level dan kategori adalah penilaian kelompok, termasuk adaptasi frontend dari ESCO.
:- multifile peran/2, membutuhkan/4.
:- dynamic peran/2, membutuhkan/4.

% Status draft_berbasis_standar
peran(backend, 'Backend Developer').
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(backend, sql, 2, wajib).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(backend, algo_ds, 2, wajib).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(backend, oop, 2, wajib).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(backend, arsitektur_api, 2, wajib).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(backend, pengujian, 2, wajib).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(backend, keamanan_aplikasi, 2, wajib).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(backend, version_control, 2, preferensi).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(backend, debugging_logging, 2, preferensi).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(backend, desain_basis_data, 2, preferensi).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(backend, database_tuning, 2, preferensi).

% Status draft_berbasis_standar
peran(data_ml, 'Data/ML Engineer').
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(data_ml, pengumpulan_data, 2, wajib).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(data_ml, persiapan_data, 2, wajib).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(data_ml, ml_terawasi, 2, wajib).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(data_ml, evaluasi_model, 2, wajib).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(data_ml, sql, 2, wajib).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(data_ml, deployment_model, 2, preferensi).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(data_ml, data_warehouse, 2, preferensi).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(data_ml, business_intelligence, 2, preferensi).

% Status draft_berbasis_standar
peran(network_security, 'Network & Security').
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(network_security, topologi_jaringan, 2, wajib).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(network_security, switch_routing, 2, wajib).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(network_security, keamanan_jaringan, 2, wajib).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(network_security, keamanan_informasi, 2, wajib).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(network_security, uji_keamanan, 2, preferensi).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(network_security, soc, 2, preferensi).
% Usulan kelompok: level minimum 2; bukan skala standar resmi.
membutuhkan(network_security, operasi_jaringan, 2, preferensi).

% Status draft_berbasis_esco
peran(frontend, 'Frontend Developer').
% Level 2 adalah usulan kelompok, bukan level ESCO. Gabungan markup dan stylesheet; wajib didukung relasi essential pada web developer.
membutuhkan(frontend, html_css, 2, wajib).
% Level 2 adalah usulan kelompok, bukan level ESCO. JavaScript secara spesifik optional; wajib adalah adaptasi peran frontend web, didukung kompetensi web programming yang lebih luas.
membutuhkan(frontend, javascript, 2, wajib).
% Level 2 adalah usulan kelompok, bukan level ESCO. Pengelompokan kompetensi antarmuka dan desain berpusat pengguna.
membutuhkan(frontend, ui_ux, 2, wajib).
% Level 2 adalah usulan kelompok, bukan level ESCO. Padanan tidak langsung; sumber lebih luas dan web services mendeskripsikan XML, bukan API REST secara spesifik. Adaptasi kelompok, perlu validasi.
membutuhkan(frontend, konsumsi_api, 2, wajib).
% Level 2 adalah usulan kelompok, bukan level ESCO. Menggantikan dummy pengujian_antarmuka; tidak ada relasi langsung pengujian antarmuka pada occupation utama.
membutuhkan(frontend, standar_web, 2, wajib).
% Level 2 adalah usulan kelompok, bukan level ESCO. Konsep sumber mencakup Git, CVS, SVN; optional untuk UI developer, essential untuk web developer. Preferensi adalah keputusan kelompok.
membutuhkan(frontend, version_control, 2, preferensi).
