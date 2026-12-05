:- consult('../load_contoh').
:- use_module('../app/cq').

:- begin_tests(cq).

test(cq1_level_dan_asal) :-
    cq1(m001, Skills),
    memberchk_skill(sql, Skills, SQL),
    assertion(SQL.status == dikuasai),
    assertion(SQL.level == 3),
    assertion(SQL.kode_mk == ef234104),
    assertion(SQL.jejak.aturan == r1),
    memberchk_skill(pengujian, Skills, Pengujian),
    assertion(Pengujian.status == belum_lulus),
    memberchk_skill(arsitektur_api, Skills, API),
    assertion(API.status == tidak_diketahui),
    assertion(API.level == null).

test(cq2_status_gap) :-
    cq2(m001, backend, Gaps),
    memberchk_skill(sql, Gaps, SQL),
    assertion(SQL.status == terpenuhi),
    assertion(SQL.level_minimum == 2),
    assertion(SQL.jejak.aturan == r2),
    memberchk_skill(pengujian, Gaps, Pengujian),
    assertion(Pengujian.status == belum_lulus),
    memberchk_skill(arsitektur_api, Gaps, API),
    assertion(API.status == tidak_diketahui).

test(cq3_kesiapan) :-
    cq3(m001, backend, Backend),
    cq3(m001, data_ml, Data),
    assertion(Backend.status == belum),
    assertion(Backend.jumlah_belum_terpenuhi == 3),
    assertion(Backend.jejak.aturan == r3),
    assertion(Data.status == hampir),
    assertion(Data.jumlah_belum_terpenuhi == 2).

test(cq4_rekomendasi_dan_penolakan) :-
    cq4(m001, backend, Hasil),
    assertion(Hasil.batas_sks == 22),
    Hasil.direkomendasikan = [MK],
    assertion(MK.kode == ef234607),
    assertion(MK.sks == 3),
    assertion(MK.skill_ditutup == [keamanan_aplikasi]),
    assertion(MK.jejak.aturan == r4),
    findall(Kode, (member(Item, Hasil.ditolak), Kode = Item.kode), Kodes),
    assertion(Kodes == [er234402, er234503]).

test(cq5_peringkat_dan_whatif) :-
    cq5(m001, Hasil),
    assertion(Hasil.paling_cocok.id == data_ml),
    Hasil.peringkat = [Data, Backend],
    assertion(Data.jumlah_belum_terpenuhi == 2),
    assertion(Data.jumlah_tidak_diketahui == 2),
    assertion(Backend.id == backend),
    assertion(Backend.jumlah_belum_terpenuhi == 3),
    assertion(Backend.jumlah_tidak_diketahui == 1),
    cq_whatif(m001, backend, data_ml, WhatIf),
    assertion(WhatIf.selisih == -1),
    assertion(WhatIf.hanya_baru == [evaluasi_model, ml_terawasi, pengumpulan_data, persiapan_data]).

test(cq6_alasan_dan_jejak) :-
    cq6(m001, backend, er234402, Ditolak),
    Ditolak.alasan = [Prasyarat],
    assertion(Prasyarat.kode == prasyarat_belum_lulus),
    assertion(Prasyarat.mata_kuliah == [er234301]),
    assertion(Ditolak.jejak.aturan == r4),
    memberchk_premis(tidak_ada, "lulus(m001,er234301,_)", Ditolak.jejak.premis),
    cq6(m001, backend, ef234201, Lulus),
    Lulus.alasan = [AlasanLulus],
    assertion(AlasanLulus.kode == sudah_lulus),
    cq6(m001, backend, ef234501, TanpaGap),
    TanpaGap.alasan = [AlasanGap],
    assertion(AlasanGap.kode == tidak_menutup_gap_wajib),
    cq6(m001, backend, ef234607, Direkomendasikan),
    assertion(Direkomendasikan.status == direkomendasikan),
    assertion(Direkomendasikan.alasan == []).

memberchk_skill(Id, Items, Item) :-
    member(Item, Items), Item.id == Id, !.

memberchk_premis(Jenis, Isi, Premis) :-
    member(Item, Premis), Item.jenis == Jenis, Item.isi == Isi, !.

:- end_tests(cq).
