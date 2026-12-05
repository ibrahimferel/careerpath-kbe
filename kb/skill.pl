% kb/skill.pl (bagian Farel)
% Dataset careerpath_skill_dataset_csv_v0_2.zip, skill_master.csv.
% Status penilaian_kelompok. Rujukan dan verifikasi lengkap di kb/sumber/careerpath_v0_2/.
% Sumber memakai status data agar adaptasi kelompok tidak dianggap kutipan langsung standar.
:- multifile skill/3.
:- dynamic skill/3.

% S282 | J.620100.020.02; J.620100.021.02
% https://jdih.kemnaker.go.id/peraturan/detail/1381/keputusan-menaker-nomor-282-tahun-2016
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
% Catatan Skill bersama Backend dan Data/ML.
skill(sql, 'SQL dan akses basis data', penilaian_kelompok).

% S282 | J.620100.022.02; J.620100.004.02
% https://jdih.kemnaker.go.id/peraturan/detail/1381/keputusan-menaker-nomor-282-tahun-2016
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(algo_ds, 'Algoritma dan struktur data', penilaian_kelompok).

% S282 | J.620100.018.02
% https://jdih.kemnaker.go.id/peraturan/detail/1381/keputusan-menaker-nomor-282-tahun-2016
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(oop, 'Pemrograman berorientasi objek', penilaian_kelompok).

% S282 | J.620100.008.01; J.620100.027.01
% https://jdih.kemnaker.go.id/peraturan/detail/1381/keputusan-menaker-nomor-282-tahun-2016
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
% Catatan Padanan tidak langsung: tidak ada unit API eksplisit dalam draf.
skill(arsitektur_api, 'Desain arsitektur dan API', penilaian_kelompok).

% S282 | J.620100.033.02; J.620100.034.02; J.620100.035.02
% https://jdih.kemnaker.go.id/peraturan/detail/1381/keputusan-menaker-nomor-282-tahun-2016
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
% Catatan Kode 033 dilaporkan tidak konsisten pada salinan PDF; verifikasi resmi.
skill(pengujian, 'Pengujian perangkat lunak', penilaian_kelompok).

% BSSN | J.62KAM00.016.1; J.62UKS00.006.1; J.62UKS00.007.1
% https://peraturan.bpk.go.id/Details/312100/peraturan-bssn-no-14-tahun-2024
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
% Catatan Padanan kandidat, bukan unit khusus keamanan aplikasi.
skill(keamanan_aplikasi, 'Keamanan aplikasi', penilaian_kelompok).

% S282 | J.620100.026.01
% https://jdih.kemnaker.go.id/peraturan/detail/1381/keputusan-menaker-nomor-282-tahun-2016
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
% Catatan SKKNI untuk Backend; ESCO untuk relasi Frontend. Konsep sumber mencakup Git, CVS, SVN; optional untuk UI developer, essential untuk web developer. Preferensi adalah keputusan kelompok.
skill(version_control, 'Version control', penilaian_kelompok).

% S282 | J.620100.025.02; J.620100.046.01
% https://jdih.kemnaker.go.id/peraturan/detail/1381/keputusan-menaker-nomor-282-tahun-2016
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
% Catatan Pengelompokan usulan dari Tabel 9; cek judul unit.
skill(debugging_logging, 'Debugging dan logging', penilaian_kelompok).

% S268 | J.62DMS00.006.1
% https://jdih.kemnaker.go.id/peraturan/detail/1975/keputusan-menteri-ketenagakerjaan-nomor-268-tahun-2020
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(desain_basis_data, 'Desain basis data', penilaian_kelompok).

% S268 | J.62DMS00.013.1
% https://jdih.kemnaker.go.id/peraturan/detail/1975/keputusan-menteri-ketenagakerjaan-nomor-268-tahun-2020
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(database_tuning, 'Database performance tuning', penilaian_kelompok).

% S299 | J.62DMI00.004.1; J.62DMI00.005.1; J.62DMI00.006.1
% https://jdih.kemnaker.go.id/peraturan/detail/1979/keputusan-menaker-nomor-299-tahun-2020
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(pengumpulan_data, 'Pengumpulan dan validasi data', penilaian_kelompok).

% S299 | J.62DMI00.008.1; J.62DMI00.009.1; J.62DMI00.011.1
% https://jdih.kemnaker.go.id/peraturan/detail/1979/keputusan-menaker-nomor-299-tahun-2020
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(persiapan_data, 'Persiapan dan pembersihan data', penilaian_kelompok).

% S299 | J.62DMI00.012.1; J.62DMI00.013.1
% https://jdih.kemnaker.go.id/peraturan/detail/1979/keputusan-menaker-nomor-299-tahun-2020
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
% Catatan ID lama dipertahankan; cakupan label mengikuti proposal.
skill(ml_terawasi, 'Pemodelan machine learning', penilaian_kelompok).

% S299 | J.62DMI00.014.1
% https://jdih.kemnaker.go.id/peraturan/detail/1979/keputusan-menaker-nomor-299-tahun-2020
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(evaluasi_model, 'Evaluasi model', penilaian_kelompok).

% S299 | J.62DMI00.017.1; J.62DMI00.019.1
% https://jdih.kemnaker.go.id/peraturan/detail/1979/keputusan-menaker-nomor-299-tahun-2020
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(deployment_model, 'Deployment dan pemeliharaan model', penilaian_kelompok).

% S268 | J.62DMS00.014.1
% https://jdih.kemnaker.go.id/peraturan/detail/1975/keputusan-menteri-ketenagakerjaan-nomor-268-tahun-2020
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(data_warehouse, 'Data warehouse', penilaian_kelompok).

% S268 | J.62DMS00.015.1
% https://jdih.kemnaker.go.id/peraturan/detail/1975/keputusan-menteri-ketenagakerjaan-nomor-268-tahun-2020
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(business_intelligence, 'Business intelligence', penilaian_kelompok).

% S321 | J.611000.003.02; J.611000.004.01
% https://jdih.kemnaker.go.id/peraturan/detail/1464/keputusan-menaker-nomor-321-tahun-2016
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(topologi_jaringan, 'Desain topologi dan pengalamatan jaringan', penilaian_kelompok).

% S321 | J.611000.012.02; J.611000.013.02; J.611000.014.02
% https://jdih.kemnaker.go.id/peraturan/detail/1464/keputusan-menaker-nomor-321-tahun-2016
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(switch_routing, 'Konfigurasi switch dan routing', penilaian_kelompok).

% S321 | J.611000.006.01; J.611000.015.01; J.611000.016.02
% https://jdih.kemnaker.go.id/peraturan/detail/1464/keputusan-menaker-nomor-321-tahun-2016
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(keamanan_jaringan, 'Keamanan jaringan', penilaian_kelompok).

% BSSN | J.62KAM00.011.2; J.62KAM00.007.1; J.62KAM00.018.2; J.62KAM00.019.2
% https://peraturan.bpk.go.id/Details/312100/peraturan-bssn-no-14-tahun-2024
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(keamanan_informasi, 'Keamanan informasi dan kontrol akses', penilaian_kelompok).

% BSSN | J.62UKS00.006.1; J.62UKS00.007.1
% https://peraturan.bpk.go.id/Details/312100/peraturan-bssn-no-14-tahun-2024
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(uji_keamanan, 'Uji keamanan siber', penilaian_kelompok).

% BSSN | J.62SOC00.006.1; J.62SOC00.011.1
% https://peraturan.bpk.go.id/Details/312100/peraturan-bssn-no-14-tahun-2024
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
skill(soc, 'Security Operations Center (SOC)', penilaian_kelompok).

% S321 | J.611000.020.01; J.611000.022.01
% https://jdih.kemnaker.go.id/peraturan/detail/1464/keputusan-menaker-nomor-321-tahun-2016
% Verifikasi rujukan_proposal_belum_verifikasi_ulang
% Catatan Unit draf mendukung optimasi dan backup; cakupan monitoring perlu verifikasi.
skill(operasi_jaringan, 'Monitoring, optimasi, dan backup jaringan', penilaian_kelompok).

% ESCO | http://data.europa.eu/esco/skill/c2999f0c-eb37-4cdf-b9b0-82107b628794; http://data.europa.eu/esco/skill/0af062de-eb43-41e9-9b96-249e2cd22d26
% https://esco.ec.europa.eu/en/use-esco/download
% Verifikasi relasi_esco_terverifikasi_pemetaan_perlu_validasi
% Catatan Gabungan markup dan stylesheet; wajib didukung relasi essential pada web developer.
skill(html_css, 'HTML dan CSS', penilaian_kelompok).

% ESCO | http://data.europa.eu/esco/skill/3cd569a2-4f88-4c1e-9995-8dce8c5e51a7; http://data.europa.eu/esco/skill/69bbd53f-fbb0-4476-b4b2-ef7844464e28
% https://esco.ec.europa.eu/en/use-esco/download
% Verifikasi relasi_esco_terverifikasi_pemetaan_perlu_validasi
% Catatan JavaScript secara spesifik optional; wajib adalah adaptasi peran frontend web, didukung kompetensi web programming yang lebih luas.
skill(javascript, 'JavaScript', penilaian_kelompok).

% ESCO | http://data.europa.eu/esco/skill/fd33c66c-70c4-40e6-b87c-5495bd3bf26e; http://data.europa.eu/esco/skill/7364cc39-b9c0-449f-9416-57723e2fd9c4; http://data.europa.eu/esco/skill/c4b1f326-224a-420a-b8b3-814a8f13b6cb
% https://esco.ec.europa.eu/en/use-esco/download
% Verifikasi relasi_esco_terverifikasi_pemetaan_perlu_validasi
% Catatan Pengelompokan kompetensi antarmuka dan desain berpusat pengguna.
skill(ui_ux, 'Desain antarmuka dan UX', penilaian_kelompok).

% ESCO | http://data.europa.eu/esco/skill/04fe962b-4017-4eb7-9139-7d69b6922bc9; http://data.europa.eu/esco/skill/f84a433f-34f1-4083-b0a3-24802623509c
% https://esco.ec.europa.eu/en/use-esco/download
% Verifikasi relasi_esco_terverifikasi_pemetaan_perlu_validasi
% Catatan Padanan tidak langsung; sumber lebih luas dan web services mendeskripsikan XML, bukan API REST secara spesifik. Adaptasi kelompok, perlu validasi.
skill(konsumsi_api, 'Konsumsi API', penilaian_kelompok).

% ESCO | http://data.europa.eu/esco/skill/8696aff0-18c0-4ba6-a4d0-9a21861b3e5e
% https://esco.ec.europa.eu/en/use-esco/download
% Verifikasi relasi_esco_terverifikasi_pemetaan_perlu_validasi
% Catatan Menggantikan dummy pengujian_antarmuka; tidak ada relasi langsung pengujian antarmuka pada occupation utama.
skill(standar_web, 'Standar pengembangan web', penilaian_kelompok).
