:- consult('../load').
:- use_module(library(csv)).
:- prolog_load_context(directory, D), assertz(direktori_uji_dataset(D)).

:- begin_tests(dataset).

baris_csv(Nama, Rows) :-
    user:direktori_uji_dataset(D),
    atomic_list_concat([D, '/../kb/sumber/careerpath_v0_2/', Nama], File),
    csv_read_file(File, [_Header|Rows], [strip(true)]).

test(skill_sama_dengan_csv) :-
    baris_csv('skill_master.csv', Rows),
    length(Rows, 29),
    findall(skill(S, N, Status),
            (member(Row, Rows), Row =.. [row,S,N,_,_,_,Status|_]), Expected),
    findall(skill(S, N, Status), skill(S, N, Status), Actual),
    assertion(Actual == Expected).

test(peran_sama_dengan_csv) :-
    baris_csv('roles.csv', Rows),
    findall(peran(P, N), member(row(P, N, _), Rows), Expected),
    findall(peran(P, N), peran(P, N), Actual),
    assertion(Actual == Expected),
    length(Actual, 4).

test(kebutuhan_sama_dengan_csv) :-
    baris_csv('role_requirements.csv', Rows),
    findall(membutuhkan(P, S, L, K),
            member(row(P, S, L, K, _, _, _), Rows), Expected),
    findall(membutuhkan(P, S, L, K), membutuhkan(P, S, L, K), Actual),
    assertion(Actual == Expected),
    length(Actual, 31),
    sort(Actual, Unik),
    assertion(same_length(Actual, Unik)),
    forall(member(membutuhkan(P, S, L, K), Actual),
           (peran(P, _), skill(S, _, _), between(1, 3, L),
            memberchk(K, [wajib, preferensi]))).

test(r1_r6_tanpa_pemetaan) :-
    snapshot((
        retractall(user:mengajarkan(_, _, _)),
        forall(skill(S, _, _),
               (status_skill(m001, S, tidak_diketahui),
                jelaskan_skill(m001, S, penjelasan(_, r1, [tidak_ada(_)])))),
        forall(member(P-Jumlah, [backend-6, data_ml-5, network_security-4, frontend-5]),
               (ringkasan_peran(m001, P, ringkasan(P, belum, Jumlah, Jumlah, 0, _)),
                rekomendasi(m001, P, [], []))),
        peran_paling_cocok(m001, network_security, _),
        whatif(m001, backend, frontend, whatif(_, _, -1, _, _))
    )).

test(r5_preferensi_dan_r6_dengan_pemetaan_terisolasi) :-
    snapshot((
        retractall(user:mengajarkan(_, _, _)),
        assertz(user:mengajarkan(ef234104, html_css, 3)),
        assertz(user:mengajarkan(ef234104, version_control, 3)),
        ringkasan_peran(m001, frontend, ringkasan(frontend, belum, 4, 4, 1, 1)),
        kesiapan(m001, backend, belum),
        jumlah_kurang(m001, backend, 6),
        jelaskan_gap(m001, frontend, html_css,
                    penjelasan(gap(m001, frontend, html_css, 2, terpenuhi(3, _)), r2, _)),
        jelaskan_kesiapan(m001, frontend, penjelasan(_, r3, _)),
        kalimat_kesiapan(m001, frontend, _)
    )).

:- end_tests(dataset).
