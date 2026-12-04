% tests/uji_aturan.pl
% Menguji aturan R1-R4 terhadap hasil hitung manual (Tabel 13 proposal) dan kasus batas.
% Memakai fakta contoh sementara (kb/contoh/contoh_sementara.pl).
% Jalankan dari akar repo:   swipl -q -g run -t halt tests/uji_aturan.pl

:- prolog_load_context(directory, D), atom_concat(D, '/../load_contoh.pl', F), consult(F).

:- dynamic gagal/1.

cek(Nama, Goal) :-
    (   \+ \+ catch(Goal, E, (format("  ERROR ~w: ~q~n", [Nama, E]), fail))
    ->  format("PASS  ~w~n", [Nama])
    ;   format("FAIL  ~w~n", [Nama]), assertz(gagal(Nama))
    ).

% profil sementara untuk kasus batas
profil(Id, Semester, IPS, Lulus) :-
    assertz(semester_berjalan(Id, Semester)),
    assertz(ips_terakhir(Id, IPS)),
    forall(member(MK-N, Lulus), assertz(lulus(Id, MK, N))).
hapus_profil(Id) :-
    retractall(lulus(Id, _, _)),
    retractall(semester_berjalan(Id, _)),
    retractall(ips_terakhir(Id, _)).

run :-
    % ---- R1: derivasi skill (hasil hitung manual Tabel 13) ----
    cek('R1 SQL M-001: nilai tertinggi AB dan A -> level 3', (status_skill(m001, sql, dikuasai(3, _)))),
    cek('R1 algoritma dan struktur data: B dan B -> level 2', (status_skill(m001, algo_ds, dikuasai(2, _)))),
    cek('R1 OOP: B -> level 2', (status_skill(m001, oop, dikuasai(2, _)))),
    cek('R1 ML terawasi: B -> level 2', (status_skill(m001, ml_terawasi, dikuasai(2, _)))),
    cek('R1 keamanan aplikasi: MK pengajar ada, belum lulus', status_skill(m001, keamanan_aplikasi, belum_lulus)),
    cek('R1 pengujian: dua MK pengajar, keduanya belum lulus', status_skill(m001, pengujian, belum_lulus)),
    cek('R1 arsitektur API: tanpa MK pengajar -> tidak diketahui (data belum tersedia)',
        status_skill(m001, arsitektur_api, tidak_diketahui)),
    cek('R1 belum lulus berbeda dari tidak diketahui',
        ( status_skill(m001, pengujian, A), status_skill(m001, arsitektur_api, B), A \== B )),

    % ---- R1: kasus batas nilai ----
    cek('R1 nilai D -> dikuasai level 0',
        ( profil(t1, 5, 3.0, [ef234104-d]),
          call_cleanup(status_skill(t1, sql, dikuasai(0, _)), hapus_profil(t1)) )),
    cek('R1 nilai C -> level 1',
        ( profil(t2, 5, 3.0, [ef234104-c]),
          call_cleanup(status_skill(t2, sql, dikuasai(1, _)), hapus_profil(t2)) )),
    cek('R1 nilai E tidak dihitung -> belum lulus',
        ( profil(t3, 5, 3.0, [ef234104-e]),
          call_cleanup(status_skill(t3, sql, belum_lulus), hapus_profil(t3)) )),
    cek('R1 level 1 pada skill dengan min 2 -> gap kurang',
        ( profil(t4, 5, 3.0, [ef234104-c]),
          call_cleanup(gap(t4, backend, sql, 2, kurang(1, _)), hapus_profil(t4)) )),

    % ---- R2 dan R3 ----
    cek('R2 M-001 Backend: SQL terpenuhi', gap(m001, backend, sql, 2, terpenuhi(3, _))),
    cek('R2 M-001 Backend: pengujian belum_lulus', gap(m001, backend, pengujian, 2, belum_lulus)),
    cek('R2 M-001 Backend: arsitektur_api tidak_diketahui', gap(m001, backend, arsitektur_api, 2, tidak_diketahui)),
    cek('R3 M-001 Backend: 3 skill wajib belum terpenuhi -> belum',
        ( jumlah_kurang(m001, backend, 3), kesiapan(m001, backend, belum) )),
    cek('R3 M-001 Data/ML: 2 skill belum terpenuhi -> hampir',
        ( jumlah_kurang(m001, data_ml, 2), kesiapan(m001, data_ml, hampir) )),
    cek('R3 ambang: 0 -> siap, 1 -> hampir, 2 -> hampir, 3 -> belum',
        ( status_dari_jumlah(0, siap), status_dari_jumlah(1, hampir),
          status_dari_jumlah(2, hampir), status_dari_jumlah(3, belum) )),

    % ---- R4 ----
    cek('R4 M-001 Backend: direkomendasikan hanya Keamanan Aplikasi (ef234607)',
        ( rekomendasi(m001, backend, Rek, _), Rek == [rek(ef234607, 3, [keamanan_aplikasi])] )),
    cek('R4 Konstruksi PL (er234402) ditolak: prasyarat Perancangan PL belum lulus',
        ( rekomendasi(m001, backend, _, Tol), member(ditolak(er234402, [prasyarat_belum_lulus([er234301])]), Tol) )),
    cek('R4 Kualitas PL (er234503) ditolak: prasyarat Perancangan PL belum lulus',
        ( rekomendasi(m001, backend, _, Tol2), member(ditolak(er234503, [prasyarat_belum_lulus([er234301])]), Tol2) )),
    cek('R4 MK yang sudah lulus tidak direkomendasikan',
        ( rekomendasi(m001, backend, Rek2, _), \+ member(rek(ef234104, _, _), Rek2) )),
    cek('R4 batas SKS M-001 (semester 5, IPS 3,14) = 22', batas_sks(m001, 22)),
    cek('R4 prasyarat asumsi dipakai: Komputasi Awan butuh Sistem Operasi',
        ( prasyarat_belum_lulus(t_kosong, ef234704, [ef234202]) )),
    cek('R4 mahasiswa tanpa Sistem Operasi: Keamanan Aplikasi ditolak (butuh SO dan Organisasi Komputer)',
        ( profil(t5, 5, 3.0, [ef234104-a]),
          call_cleanup(( rekomendasi(t5, backend, _, Tol3),
                         member(ditolak(ef234607, [prasyarat_belum_lulus(B3)]), Tol3),
                         msort(B3, [ef234202, ef234203]) ), hapus_profil(t5)) )),
    cek('R4 batas SKS: kandidat ke-2 ditolak bila total melebihi batas',
        ( pilih_dalam_batas([t(-1, 3, mk_a, [x]), t(-1, 3, mk_b, [y])], 5, Dp, Dt),
          Dp == [rek(mk_a, 3, [x])], Dt == [ditolak(mk_b, [melebihi_batas_sks(6, 5)])] )),
    cek('R4 urutan: MK yang menutup lebih banyak gap didahulukan',
        ( pilih_dalam_batas([t(-2, 3, mk_a, [x, y]), t(-1, 3, mk_b, [z])], 10, Dp2, []),
          Dp2 = [rek(mk_a, _, _), rek(mk_b, _, _)] )),
    cek('R4 mode batas tetap memakai 20 SKS',
        ( retractall(mode_batas_sks(_)), assertz(mode_batas_sks(tetap)),
          call_cleanup(batas_sks(m001, 20), ( retractall(mode_batas_sks(_)), assertz(mode_batas_sks(pasal51)) )) )),
    cek('CQ6 alasan: Konstruksi PL tidak direkomendasikan karena prasyarat',
        alasan_tidak_direkomendasikan(m001, backend, er234402, [prasyarat_belum_lulus([er234301])])),
    cek('CQ6 alasan: Struktur Data sudah lulus',
        alasan_tidak_direkomendasikan(m001, backend, ef234201, [sudah_lulus])),
    cek('CQ6 alasan: Pemrograman Berbasis Kerangka Kerja tidak menutup gap wajib Backend',
        alasan_tidak_direkomendasikan(m001, backend, ef234501, [tidak_menutup_gap_wajib])),

    % ---- peningkatan setelah mengambil rekomendasi ----
    cek('Setelah Keamanan Aplikasi lulus (A): gap Backend turun 3 -> 2, kesiapan hampir',
        ( findall(MK-N, lulus(m001, MK, N), Asli),
          profil(t6, 5, 3.14, [ef234607-a|Asli]),
          call_cleanup(( jumlah_kurang(t6, backend, 2), kesiapan(t6, backend, hampir) ), hapus_profil(t6)) )),

    % ---- peran tidak terdaftar tidak boleh dianggap siap ----
    cek('R3 peran tidak terdaftar: kesiapan gagal (bukan siap)', \+ kesiapan(m001, peran_tidak_ada, _)),
    cek('R4 peran tidak terdaftar: rekomendasi gagal', \+ rekomendasi(m001, peran_tidak_ada, _, _)),
    cek('laporan peran tidak terdaftar: tidak error', with_output_to(string(_), laporan(m001, peran_tidak_ada))),
    cek('laporan peran tidak terdaftar: memuat pesan', ( with_output_to(string(O2), laporan(m001, peran_tidak_ada)), sub_string(O2, _, _, _, "tidak terdaftar") )),
    cek('R3 peran terdaftar tetap bekerja setelah perbaikan', kesiapan(m001, backend, belum)),

    (   gagal(_) -> aggregate_all(count, gagal(_), C), format("~n~w pemeriksaan GAGAL~n", [C]), halt(1)
    ;   format("~nSemua pemeriksaan lulus~n") ).
