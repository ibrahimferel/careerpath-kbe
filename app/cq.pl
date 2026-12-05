:- module(cq, [cq1/2, cq2/3, cq3/3, cq4/3, cq5/2, cq6/4, cq_whatif/4]).

cq1(M, Hasil) :-
    findall(S-N, user:skill(S, N, _), Facts),
    sort(Facts, Skills),
    maplist(skill_mahasiswa(M), Skills, Hasil).

skill_mahasiswa(M, S-N, Hasil) :-
    user:status_skill(M, S, Status),
    once(user:kalimat_skill(M, S, Kalimat)),
    once(user:jelaskan_skill(M, S, Penjelasan)),
    nilai_status(Status, Jenis, Level, MK),
    jejak(Penjelasan, Jejak),
    Hasil = _{id:S, nama:N, status:Jenis, level:Level, kode_mk:MK,
              penjelasan:Kalimat, jejak:Jejak}.

cq2(M, P, Hasil) :-
    user:peran_terdaftar(P),
    user:daftar_gap(M, P, Gaps),
    maplist(gap_mahasiswa(M, P), Gaps, Hasil).

gap_mahasiswa(M, P, gap(S, Min, Status), Hasil) :-
    user:nama_skill(S, N),
    Penjelasan = penjelasan(gap(M, P, S, Min, Status), _, _),
    once(user:jelaskan_gap(M, P, S, Penjelasan)),
    nilai_status(Status, Jenis, Level, MK),
    jejak(Penjelasan, Jejak),
    Hasil = _{id:S, nama:N, status:Jenis, level_minimum:Min, level:Level,
              kode_mk:MK, jejak:Jejak}.

nilai_status(dikuasai(L, MK), dikuasai, L, MK).
nilai_status(terpenuhi(L, MK), terpenuhi, L, MK).
nilai_status(kurang(L, MK), kurang, L, MK).
nilai_status(belum_lulus, belum_lulus, null, null).
nilai_status(tidak_diketahui, tidak_diketahui, null, null).

cq3(M, P, Hasil) :-
    user:kesiapan(M, P, Status),
    user:jumlah_kurang(M, P, Jumlah),
    once(user:kalimat_kesiapan(M, P, Kalimat)),
    once(user:jelaskan_kesiapan(M, P, Penjelasan)),
    jejak(Penjelasan, Jejak),
    Hasil = _{status:Status, jumlah_belum_terpenuhi:Jumlah, penjelasan:Kalimat, jejak:Jejak}.

cq4(M, P, Hasil) :-
    user:rekomendasi(M, P, Rek, Ditolak),
    user:batas_sks(M, Batas),
    maplist(mk_direkomendasikan(M, P), Rek, R),
    maplist(mk_ditolak(M, P), Ditolak, D),
    Hasil = _{batas_sks:Batas, direkomendasikan:R, ditolak:D}.

mk_direkomendasikan(M, P, rek(MK, SKS, Skills), Hasil) :-
    cq6(M, P, MK, Rincian),
    Hasil = Rincian.put(_{sks:SKS, skill_ditutup:Skills}).

mk_ditolak(M, P, ditolak(MK, _), Hasil) :-
    cq6(M, P, MK, Hasil).

cq5(M, _{peringkat:Peringkat, paling_cocok:Cocok}) :-
    user:bandingkan_peran(M, Ringkasan),
    maplist(ringkasan_json, Ringkasan, Peringkat),
    (   user:peran_paling_cocok(M, _, Terbaik)
    ->  ringkasan_json(Terbaik, Cocok)
    ;   Cocok = null
    ).

cq_whatif(M, Asal, Baru, Hasil) :-
    user:whatif(M, Asal, Baru, whatif(RA, RB, Selisih, HanyaBaru, HanyaAsal)),
    ringkasan_json(RA, A),
    ringkasan_json(RB, B),
    Hasil = _{asal:A, baru:B, selisih:Selisih, hanya_baru:HanyaBaru, hanya_asal:HanyaAsal}.

ringkasan_json(ringkasan(P, Status, NB, NT, NP, Total), Hasil) :-
    user:nama_peran(P, Nama),
    Hasil = _{id:P, nama:Nama, status:Status, jumlah_belum_terpenuhi:NB,
              jumlah_tidak_diketahui:NT, preferensi_terpenuhi:NP, preferensi_total:Total}.

cq6(M, P, MK, Hasil) :-
    once(user:matakuliah(MK, Nama, _, _, _)),
    once(user:jelaskan_rekomendasi(M, P, MK, Penjelasan)),
    once(user:kalimat_rekomendasi(M, P, MK, Kalimat)),
    Penjelasan = penjelasan(Kesimpulan, _, _),
    keputusan_mk(Kesimpulan, Status, Alasan),
    maplist(alasan_json, Alasan, AlasanJSON),
    jejak(Penjelasan, Jejak),
    Hasil = _{kode:MK, nama:Nama, status:Status, alasan:AlasanJSON,
              penjelasan:Kalimat, jejak:Jejak}.

keputusan_mk(direkomendasikan(_, _, _), direkomendasikan, []).
keputusan_mk(ditolak(_, _, _, Alasan), ditolak, Alasan).
keputusan_mk(tidak_direkomendasikan(_, _, _, Alasan), tidak_direkomendasikan, [Alasan]).

alasan_json(prasyarat_belum_lulus(MK), _{kode:prasyarat_belum_lulus, mata_kuliah:MK}).
alasan_json(melebihi_batas_sks(Total, Batas),
            _{kode:melebihi_batas_sks, total_sks:Total, batas_sks:Batas}).
alasan_json(sudah_lulus, _{kode:sudah_lulus}).
alasan_json(tidak_menutup_gap_wajib, _{kode:tidak_menutup_gap_wajib}).

jejak(penjelasan(Kesimpulan, Aturan, Premis), Hasil) :-
    with_output_to(string(Teks), user:tulis_term(Kesimpulan)),
    maplist(premis_json, Premis, Daftar),
    Hasil = _{aturan:Aturan, kesimpulan:Teks, premis:Daftar}.

premis_json(sub(Penjelasan), _{jenis:sub, jejak:Jejak}) :-
    !,
    jejak(Penjelasan, Jejak).
premis_json(Premis, _{jenis:Jenis, isi:Isi}) :-
    Premis =.. [Jenis, Term],
    with_output_to(string(Isi), user:tulis_term(Term)).
