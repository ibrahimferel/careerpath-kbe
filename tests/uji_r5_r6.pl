% tests/uji_r5_r6.pl
% Menguji aturan R5 (what-if peran lain) dan R6 (jejak penjelasan) di rules/rules.pl.
% Memakai fakta contoh sementara (kb/contoh/contoh_sementara.pl), sama seperti tests/uji_aturan.pl.
% Jalankan dari akar repo:   swipl -q -g run -t halt tests/uji_r5_r6.pl

:- prolog_load_context(directory, D), atom_concat(D, '/../load_contoh.pl', F), consult(F).

:- dynamic gagal/1.

cek(Nama, Goal) :-
    (   \+ \+ catch(Goal, E, (format("  ERROR ~w: ~q~n", [Nama, E]), fail))
    ->  format("PASS  ~w~n", [Nama])
    ;   format("FAIL  ~w~n", [Nama]), assertz(gagal(Nama))
    ).

profil(Id, Semester, IPS, Lulus) :-
    assertz(semester_berjalan(Id, Semester)),
    assertz(ips_terakhir(Id, IPS)),
    forall(member(MK-N, Lulus), assertz(lulus(Id, MK, N))).
hapus_profil(Id) :-
    retractall(lulus(Id, _, _)),
    retractall(semester_berjalan(Id, _)),
    retractall(ips_terakhir(Id, _)).

% Peran sementara untuk menguji skill preferensi dan urutan peringkat.
peran_uji :-
    assertz(peran(uji_pref, 'Peran Uji Preferensi')),
    assertz(membutuhkan(uji_pref, sql, 2, wajib)),
    assertz(membutuhkan(uji_pref, oop, 2, preferensi)),
    assertz(membutuhkan(uji_pref, pengujian, 2, preferensi)).
hapus_peran_uji :-
    retractall(peran(uji_pref, _)),
    retractall(membutuhkan(uji_pref, _, _, _)).

teks_memuat(Goal, Teks, Sub) :- call(Goal), sub_atom(Teks, _, _, _, Sub).

run :-
    % ---- R5: ringkasan dan perbandingan peran ----
    cek('R5 ringkasan Backend M-001: belum, 3 belum terpenuhi, 1 data belum tersedia',
        ringkasan_peran(m001, backend, ringkasan(backend, belum, 3, 1, 0, 0))),
    cek('R5 ringkasan Data/ML M-001: hampir, 2 belum terpenuhi, 2 data belum tersedia',
        ringkasan_peran(m001, data_ml, ringkasan(data_ml, hampir, 2, 2, 0, 0))),
    cek('R5 ringkasan sama dengan R3 (kesiapan dan jumlah_kurang)',
        forall(peran(P, _), ( ringkasan_peran(m001, P, ringkasan(P, S, N, _, _, _)),
                              kesiapan(m001, P, S), jumlah_kurang(m001, P, N) ))),
    cek('R5 urutan peran M-001: Data/ML lalu Backend',
        ( bandingkan_peran(m001, D1), D1 = [ringkasan(data_ml, _, _, _, _, _), ringkasan(backend, _, _, _, _, _)] )),
    cek('R5 CQ5 peran paling cocok M-001 = Data/ML', peran_paling_cocok(m001, data_ml, _)),
    cek('R5 peran tidak terdaftar: ringkasan gagal', \+ ringkasan_peran(m001, peran_tidak_ada, _)),
    cek('R5 preferensi dihitung terpisah dan tidak mengubah kesiapan',
        ( peran_uji,
          call_cleanup(( ringkasan_peran(m001, uji_pref, ringkasan(uji_pref, siap, 0, 0, 1, 2)),
                         kesiapan(m001, uji_pref, siap) ), hapus_peran_uji) )),
    cek('R5 peran dengan skill wajib paling sedikit belum terpenuhi berada di urutan pertama',
        ( peran_uji,
          call_cleanup(( bandingkan_peran(m001, [ringkasan(uji_pref, _, _, _, _, _)|_]) ), hapus_peran_uji) )),

    % ---- R5: what-if ----
    cek('R5 what-if Backend -> Data/ML: selisih -1',
        whatif(m001, backend, data_ml, whatif(_, _, -1, _, _))),
    cek('R5 what-if: skill yang hanya diminta Data/ML',
        whatif(m001, backend, data_ml, whatif(_, _, _, [evaluasi_model, ml_terawasi, pengumpulan_data, persiapan_data], _))),
    cek('R5 what-if: SQL dipakai kedua peran, tidak muncul di daftar perbedaan',
        ( whatif(m001, backend, data_ml, whatif(_, _, _, HB, HA)), \+ member(sql, HB), \+ member(sql, HA) )),
    cek('R5 what-if peran ke dirinya sendiri: selisih 0',
        whatif(m001, backend, backend, whatif(_, _, 0, [], []))),
    cek('R5 what-if memakai profil lain: tanpa transkrip, Backend 6 belum terpenuhi',
        ( profil(t1, 3, 3.0, []),
          call_cleanup(whatif(t1, data_ml, backend, whatif(_, ringkasan(backend, belum, 6, 1, 0, 0), _, _, _)), hapus_profil(t1)) )),
    cek('R5 laporan what-if peran tidak terdaftar: tidak error',
        with_output_to(string(_), laporan_whatif(m001, backend, peran_tidak_ada))),

    % ---- R6: penjelasan R1 ----
    cek('R6 R1 dikuasai: memuat fakta lulus, nilai_level, dan mengajarkan',
        ( jelaskan_skill(m001, sql, penjelasan(status_skill(m001, sql, dikuasai(3, MK)), r1, Pr)),
          memberchk(fakta(lulus(m001, MK, _)), Pr),
          memberchk(fakta(nilai_level(_, 3)), Pr),
          memberchk(fakta(mengajarkan(MK, sql, 3)), Pr) )),
    cek('R6 R1 belum lulus: memuat MK pengajar dan tidak_ada lulus',
        ( jelaskan_skill(m001, pengujian, penjelasan(_, r1, Pr2)),
          memberchk(fakta(mengajarkan(er234402, pengujian, 3)), Pr2),
          memberchk(tidak_ada(lulus(m001, er234402, _)), Pr2) )),
    cek('R6 R1 tidak diketahui: tidak_ada mengajarkan (data belum tersedia)',
        jelaskan_skill(m001, arsitektur_api, penjelasan(_, r1, [tidak_ada(mengajarkan(_, arsitektur_api, _))]))),
    cek('R6 R1 nilai E tercatat sebagai fakta, bukan tidak_ada',
        ( profil(t2, 5, 3.0, [ef234104-e]),
          call_cleanup(( jelaskan_skill(t2, sql, penjelasan(_, r1, Pr3)),
                         memberchk(fakta(lulus(t2, ef234104, e)), Pr3) ), hapus_profil(t2)) )),
    cek('R6 belum lulus dan data belum tersedia menghasilkan kalimat berbeda',
        ( kalimat_skill(m001, pengujian, K1), kalimat_skill(m001, arsitektur_api, K2), K1 \== K2,
          sub_atom(K1, _, _, _, 'belum lulus'), sub_atom(K2, _, _, _, 'data belum tersedia') )),

    % ---- R6: penjelasan R2 dan R3 ----
    cek('R6 R2 memuat kebutuhan peran dan sub-penjelasan R1',
        ( jelaskan_gap(m001, backend, sql, penjelasan(_, r2, [fakta(membutuhkan(backend, sql, 2, wajib)), sub(penjelasan(_, r1, _)), hasil(3 >= 2)])) )),
    cek('R6 R3 memuat satu sub-penjelasan untuk setiap skill wajib',
        ( jelaskan_kesiapan(m001, backend, penjelasan(kesiapan(m001, backend, belum), r3, Pr4)),
          aggregate_all(count, member(sub(_), Pr4), 6),
          memberchk(hasil(jumlah_belum_terpenuhi(3)), Pr4) )),
    cek('R6 kalimat kesiapan menyebut data belum tersedia',
        teks_memuat(kalimat_kesiapan(m001, data_ml, T1), T1, 'data belum tersedia')),

    % ---- R6: penjelasan R4 (CQ6) ----
    cek('R6 R4 direkomendasikan: memuat prasyarat, bukti lulus, dan batas SKS',
        ( jelaskan_rekomendasi(m001, backend, ef234607, penjelasan(direkomendasikan(m001, backend, ef234607), r4, Pr5)),
          memberchk(fakta(prasyarat(ef234607, ef234202)), Pr5),
          memberchk(fakta(lulus(m001, ef234202, bc)), Pr5),
          memberchk(fakta(batas_sks_pasal51(5, 3.14, 22)), Pr5),
          memberchk(hasil(total_sks(3) =< batas(22)), Pr5) )),
    cek('R6 R4 ditolak: prasyarat Perancangan PL tidak ada di transkrip',
        ( jelaskan_rekomendasi(m001, backend, er234402, penjelasan(ditolak(m001, backend, er234402, _), r4, Pr6)),
          memberchk(tidak_ada(lulus(m001, er234301, _)), Pr6) )),
    cek('R6 R4 sudah lulus', jelaskan_rekomendasi(m001, backend, ef234201,
        penjelasan(tidak_direkomendasikan(m001, backend, ef234201, sudah_lulus), r4, [fakta(lulus(m001, ef234201, b))]))),
    cek('R6 R4 tidak menutup gap wajib',
        jelaskan_rekomendasi(m001, backend, ef234501, penjelasan(tidak_direkomendasikan(_, _, _, tidak_menutup_gap_wajib), r4, _))),
    cek('R6 R4 prasyarat asumsi ditandai: Keamanan Aplikasi ditolak tanpa SO, Komputasi Awan memakai prasyarat_asumsi',
        ( profil(t3, 5, 3.0, [ef234104-a]),
          assertz(mengajarkan(ef234704, keamanan_aplikasi, 3)),
          call_cleanup(( jelaskan_rekomendasi(t3, backend, ef234704, penjelasan(ditolak(_, _, _, _), r4, Pr7)),
                         memberchk(fakta(prasyarat_asumsi(ef234704, ef234202)), Pr7),
                         kalimat_rekomendasi(t3, backend, ef234704, T7),
                         sub_atom(T7, _, _, _, 'asumsi kelompok') ),
                       ( hapus_profil(t3), retract(mengajarkan(ef234704, keamanan_aplikasi, 3)) )) )),
    % Data contoh tidak cukup banyak untuk melewati batas SKS (batas_sks_tetap/1 statis), jadi bagian
    % penjelasan alasan batas SKS diuji langsung.
    cek('R6 R4 alasan batas SKS: memuat asal batas dan total melebihi batas',
        ( premis_satu_alasan(melebihi_batas_sks(25, 22), m001, ef234607, 22, Pr8),
          memberchk(fakta(batas_sks_pasal51(5, 3.14, 22)), Pr8),
          memberchk(hasil(total_sks(25) > batas(22)), Pr8),
          teks_alasan(melebihi_batas_sks(25, 22), ef234607, T8),
          sub_atom(T8, _, _, _, 'melebihi batas 22 SKS') )),
    cek('R6 kalimat rekomendasi Keamanan Aplikasi sesuai contoh brief',
        teks_memuat(kalimat_rekomendasi(m001, backend, ef234607, T9), T9, 'mewajibkan Keamanan aplikasi level 2')),
    cek('R6 R4 sejalan dengan alasan_tidak_direkomendasikan/4 (CQ6)',
        forall(member(MK2, [ef234607, er234402, ef234201, ef234501]),
               ( alasan_tidak_direkomendasikan(m001, backend, MK2, A),
                 jelaskan_rekomendasi(m001, backend, MK2, penjelasan(K, r4, _)),
                 cocok_alasan(A, K) ))),

    % ---- keluaran teks tidak error ----
    cek('laporan_penjelasan, laporan_perbandingan, dan cetak_penjelasan tidak error',
        with_output_to(string(_), ( laporan_penjelasan(m001, backend), laporan_penjelasan(m001, data_ml),
                                    laporan_perbandingan(m001), laporan_whatif(m001, backend, data_ml),
                                    jelaskan_kesiapan(m001, backend, P), cetak_penjelasan(P) ))),
    cek('laporan_penjelasan peran tidak terdaftar: memuat pesan',
        ( with_output_to(string(O), laporan_penjelasan(m001, peran_tidak_ada)), sub_string(O, _, _, _, "tidak terdaftar") )),

    (   gagal(_) -> aggregate_all(count, gagal(_), C), format("~n~w pemeriksaan GAGAL~n", [C]), halt(1)
    ;   format("~nSemua pemeriksaan lulus~n") ).

cocok_alasan([direkomendasikan], direkomendasikan(_, _, _)).
cocok_alasan(A, ditolak(_, _, _, A)).
cocok_alasan([sudah_lulus], tidak_direkomendasikan(_, _, _, sudah_lulus)).
cocok_alasan([tidak_menutup_gap_wajib], tidak_direkomendasikan(_, _, _, tidak_menutup_gap_wajib)).
