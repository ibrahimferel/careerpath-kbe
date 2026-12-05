% rules/rules.pl
% Aturan inferensi R1-R6.
%   R1-R4 rantai penalaran utama (Ferel); R5 what-if peran lain dan R6 jejak penjelasan (Raynald), di bagian bawah.
%
% Alur:  lulus/3 --R1--> status skill --R2--> gap --R3--> kesiapan --R4--> rekomendasi MK
%
% Istilah status skill (hasil R1):
%   dikuasai(Level, MK)  skill dikuasai; Level 0..3 dari nilai TERTINGGI di antara MK pengajarnya; MK = MK asal level.
%   belum_lulus          ada MK pengajar skill di KB, tetapi tidak ada yang lulus (atau hanya nilai E).
%   tidak_diketahui      TIDAK ADA MK pengajar skill di KB (data belum tersedia; asumsi dunia terbuka).
%
% Istilah hasil gap (hasil R2) untuk setiap skill WAJIB peran:
%   terpenuhi(L, MK) | kurang(L, MK) | belum_lulus | tidak_diketahui

:- dynamic mode_batas_sks/1.
% Keputusan: coba Pasal 51 dulu; jika terlalu rumit ganti menjadi mode_batas_sks(tetap).
mode_batas_sks(pasal51).

% ============================================================
% R1. Derivasi skill dari transkrip
% ============================================================
% level_dari_mk(+Mhs, ?Skill, ?MK, -Level): level yang diberikan satu MK pengajar.
% Level = min(level dari nilai, level ajar MK). Nilai E tidak punya level, jadi tidak dihitung.
level_dari_mk(M, Skill, MK, Level) :-
    mengajarkan(MK, Skill, LevelAjar),
    lulus(M, MK, Nilai),
    nilai_level(Nilai, LevelNilai),
    Level is min(LevelNilai, LevelAjar).

% status_skill(+Mhs, +Skill, -Status)
status_skill(M, Skill, dikuasai(Level, MK)) :-
    aggregate_all(max(L, K), level_dari_mk(M, Skill, K, L), max(Level, MK)),
    !.
status_skill(_, Skill, belum_lulus) :-
    mengajarkan(_, Skill, _),
    !.
status_skill(_, _, tidak_diketahui).

% ============================================================
% R2. Gap terhadap skill wajib peran
% ============================================================
% gap(+Mhs, +Peran, ?Skill, ?LevelMin, -Hasil)
gap(M, Peran, Skill, LevelMin, Hasil) :-
    membutuhkan(Peran, Skill, LevelMin, wajib),
    status_skill(M, Skill, Status),
    hasil_gap(Status, LevelMin, Hasil).

hasil_gap(dikuasai(L, MK), Min, terpenuhi(L, MK)) :- L >= Min, !.
hasil_gap(dikuasai(L, MK), _,   kurang(L, MK))    :- !.
hasil_gap(belum_lulus,     _,   belum_lulus)      :- !.
hasil_gap(tidak_diketahui, _,   tidak_diketahui).

daftar_gap(M, Peran, Daftar) :-
    findall(gap(S, Min, H), gap(M, Peran, S, Min, H), Daftar).

% ============================================================
% R3. Kesiapan peran
% ============================================================
% Peran yang tidak terdaftar tidak boleh dianggap siap: tanpa kebutuhan skill, jumlah kurang = 0.
% kesiapan/3, rekomendasi/4, dan laporan/2 hanya berlaku untuk peran yang ada di KB.
peran_terdaftar(Peran) :- peran(Peran, _), !.

% Skill wajib yang kurang, belum lulus, atau tidak diketahui dihitung sebagai belum terpenuhi.
skill_belum_terpenuhi(M, Peran, Daftar) :-
    findall(S-H, ( gap(M, Peran, S, _, H), H \= terpenuhi(_, _) ), Daftar).

jumlah_kurang(M, Peran, N) :-
    skill_belum_terpenuhi(M, Peran, Daftar),
    length(Daftar, N).

% kesiapan(+Mhs, +Peran, -Status)   Status = siap | hampir | belum
kesiapan(M, Peran, Status) :-
    peran_terdaftar(Peran),
    jumlah_kurang(M, Peran, N),
    status_dari_jumlah(N, Status).

status_dari_jumlah(0, siap)   :- !.
status_dari_jumlah(N, hampir) :- N =< 2, !.     % keputusan: kurang 1 sampai 2 skill wajib = hampir
status_dari_jumlah(_, belum).

% ============================================================
% R4. Rekomendasi mata kuliah dengan constraint
% ============================================================
% Kandidat = MK yang belum lulus dan mengajarkan skill wajib yang masih kurang atau belum lulus.
% MK dipilih jika prasyaratnya lulus (nilai minimal D) dan total SKS tidak melewati batas.
% Urutan: paling banyak menutup gap, lalu SKS lebih kecil, lalu kode.

sudah_lulus(M, MK) :- lulus(M, MK, N), N \== e.

memenuhi_prasyarat(M, Pra) :-
    lulus(M, Pra, N),
    nilai_memenuhi_prasyarat(N).

prasyarat_belum_lulus(M, MK, Belum) :-
    findall(P, ( prasyarat_berlaku(MK, P), \+ memenuhi_prasyarat(M, P) ), Belum).

dapat_ditutup(kurang(_, _)).
dapat_ditutup(belum_lulus).

% kandidat(+Mhs, +Peran, ?MK, -SkillDitutup)
kandidat(M, Peran, MK, SkillDitutup) :-
    bagof(S, Min^H^Aj^( gap(M, Peran, S, Min, H),
                        dapat_ditutup(H),
                        mengajarkan(MK, S, Aj),
                        Aj >= Min ),
          SkillDitutup),
    \+ sudah_lulus(M, MK).

% batas_sks(+Mhs, -Batas): Pasal 51 bila data semester dan IPS tersedia, selain itu angka tetap.
batas_sks(M, Batas) :-
    mode_batas_sks(pasal51),
    semester_berjalan(M, Sem),
    ips_terakhir(M, IPS),
    !,
    batas_sks_pasal51(Sem, IPS, Batas).
batas_sks(_, Batas) :-
    batas_sks_tetap(Batas).

% rekomendasi(+Mhs, +Peran, -Rek, -Ditolak)
%   Rek     = [rek(MK, SKS, SkillDitutup), ...]  berurutan menurut prioritas
%   Ditolak = [ditolak(MK, [Alasan, ...]), ...]
%   Alasan  = prasyarat_belum_lulus([MK, ...]) | melebihi_batas_sks(TotalJikaDiambil, Batas)
rekomendasi(M, Peran, Rek, Ditolak) :-
    peran_terdaftar(Peran),
    batas_sks(M, Batas),
    findall(MK-Sk, kandidat(M, Peran, MK, Sk), Kandidat),
    findall(t(NegN, SKS, MK, Sk),
            ( member(MK-Sk, Kandidat),
              prasyarat_belum_lulus(M, MK, []),
              matakuliah(MK, _, SKS, _, _),
              length(Sk, N), NegN is -N ),
            Eligible0),
    sort(0, @=<, Eligible0, Eligible),
    findall(ditolak(MK, [prasyarat_belum_lulus(Belum)]),
            ( member(MK-_, Kandidat),
              prasyarat_belum_lulus(M, MK, Belum),
              Belum \== [] ),
            DitolakPrasyarat),
    pilih_dalam_batas(Eligible, Batas, Rek, DitolakSks),
    append(DitolakPrasyarat, DitolakSks, Ditolak).

% pilih_dalam_batas(+Urut, +Batas, -Dipilih, -Ditolak): ambil berurutan selama total SKS <= Batas.
pilih_dalam_batas(Urut, Batas, Dipilih, Ditolak) :-
    pilih_(Urut, 0, Batas, Dipilih, Ditolak).

pilih_([], _, _, [], []).
pilih_([t(_, SKS, MK, Sk)|T], Total, Batas, [rek(MK, SKS, Sk)|D], X) :-
    Total1 is Total + SKS,
    Total1 =< Batas,
    !,
    pilih_(T, Total1, Batas, D, X).
pilih_([t(_, SKS, MK, _)|T], Total, Batas, D, [ditolak(MK, [melebihi_batas_sks(Total1, Batas)])|X]) :-
    Total1 is Total + SKS,
    pilih_(T, Total, Batas, D, X).

% alasan_tidak_direkomendasikan(+Mhs, +Peran, +MK, -Alasan)   (bahan CQ6)
alasan_tidak_direkomendasikan(M, Peran, MK, Alasan) :-
    rekomendasi(M, Peran, Rek, Ditolak),
    (   member(rek(MK, _, _), Rek)       -> Alasan = [direkomendasikan]
    ;   member(ditolak(MK, A), Ditolak)  -> Alasan = A
    ;   sudah_lulus(M, MK)               -> Alasan = [sudah_lulus]
    ;   Alasan = [tidak_menutup_gap_wajib]
    ).

% ============================================================
% Laporan teks sederhana (untuk uji cepat; jejak penjelasan lengkap = R6 di bawah)
% ============================================================
laporan(_, Peran) :-
    \+ peran_terdaftar(Peran),
    !,
    format("Peran ~w tidak terdaftar di knowledge base.~n", [Peran]).
laporan(M, Peran) :-
    peran(Peran, NamaPeran),
    format("Mahasiswa ~w, target ~w~n", [M, NamaPeran]),
    daftar_gap(M, Peran, Gaps),
    forall(member(gap(S, Min, H), Gaps),
           format("  skill ~w (min ~w): ~w~n", [S, Min, H])),
    kesiapan(M, Peran, K), jumlah_kurang(M, Peran, N),
    format("Kesiapan: ~w (~w skill wajib belum terpenuhi)~n", [K, N]),
    rekomendasi(M, Peran, Rek, Ditolak),
    batas_sks(M, B),
    format("Rekomendasi (batas ~w SKS):~n", [B]),
    forall(member(rek(MK, SKS, Sk), Rek),
           ( matakuliah(MK, Nama, _, _, _),
             format("  + ~w ~w (~w SKS) menutup ~w~n", [MK, Nama, SKS, Sk]) )),
    forall(member(ditolak(MK, A), Ditolak),
           ( matakuliah(MK, Nama, _, _, _),
             format("  - ~w ~w ditolak: ~w~n", [MK, Nama, A]) )).

% ############################################################
% R5 dan R6 (Raynald). Dibangun di atas R1-R4 tanpa mengubahnya.
%
% R5  ringkasan_peran/3, bandingkan_peran/2, peran_paling_cocok/3 (CQ5), whatif/4
% R6  jelaskan_skill/3 (R1), jelaskan_gap/4 (R2), jelaskan_kesiapan/3 (R3), jelaskan_rekomendasi/4 (R4, CQ6)
%     -> penjelasan terstruktur: penjelasan(Kesimpulan, Aturan, Premis)
%     kalimat_skill/3, kalimat_kesiapan/3, kalimat_rekomendasi/4 -> penjelasan sebagai kalimat (untuk web dan laporan)
%     cetak_penjelasan/1, laporan_penjelasan/2, laporan_perbandingan/1, laporan_whatif/3 -> keluaran teks
%
% Bentuk premis pada penjelasan(Kesimpulan, Aturan, Premis):
%   fakta(F)       fakta KB yang dipakai, mis. fakta(lulus(m001, ef234104, ab))
%   tidak_ada(F)   negasi sebagai kegagalan: tidak ada fakta yang cocok dengan F
%   hasil(H)       hasil hitungan antara, mis. hasil(level(sql) = min(3, 3))
%   sub(P)         penjelasan lain (bersarang) yang menjadi dasar kesimpulan ini

% ############################################################

% ============================================================
% R5. What-if peran lain
% ============================================================
% Aturan R1-R4 dijalankan ulang dengan fakta peran yang berbeda. Tidak ada aturan baru untuk peran tertentu.

% gap_preferensi(+M, +Peran, ?Skill, ?Min, -Hasil): seperti R2, untuk skill PREFERENSI.
% Preferensi tidak memengaruhi kesiapan, hanya peringkat peran (lihat bandingkan_peran/2).
gap_preferensi(M, Peran, Skill, Min, Hasil) :-
    membutuhkan(Peran, Skill, Min, preferensi),
    status_skill(M, Skill, Status),
    hasil_gap(Status, Min, Hasil).

% ringkasan_peran(+M, +Peran, -Ringkasan)
%   Ringkasan = ringkasan(Peran, Status, NBelum, NTidakDiketahui, NPrefTerpenuhi, NPref)
%   NBelum          skill wajib belum terpenuhi (kurang, belum_lulus, atau tidak_diketahui), sama dengan R3
%   NTidakDiketahui bagian dari NBelum yang berstatus data belum tersedia
%   NPrefTerpenuhi  skill preferensi yang sudah terpenuhi, dari NPref skill preferensi
ringkasan_peran(M, Peran, ringkasan(Peran, Status, NBelum, NTd, NPrefOk, NPref)) :-
    peran_terdaftar(Peran),
    kesiapan(M, Peran, Status),
    jumlah_kurang(M, Peran, NBelum),
    aggregate_all(count, gap(M, Peran, _, _, tidak_diketahui), NTd),
    aggregate_all(count, gap_preferensi(M, Peran, _, _, _), NPref),
    aggregate_all(count, gap_preferensi(M, Peran, _, _, terpenuhi(_, _)), NPrefOk).

% bandingkan_peran(+M, -Daftar): ringkasan semua peran di KB, dari yang paling cocok.
% Urutan: (1) skill wajib belum terpenuhi paling sedikit; (2) data belum tersedia paling sedikit, karena hasilnya
% lebih pasti; (3) skill preferensi terpenuhi paling banyak; (4) id peran.
bandingkan_peran(M, Daftar) :-
    findall(P, peran(P, _), Ps0),
    sort(Ps0, Ps),
    findall(k(NB, NTd, NegPref, P)-R,
            ( member(P, Ps),
              ringkasan_peran(M, P, R),
              R = ringkasan(P, _, NB, NTd, NPrefOk, _),
              NegPref is -NPrefOk ),
            Pasangan),
    keysort(Pasangan, Urut),
    pairs_values(Urut, Daftar).

% peran_paling_cocok(+M, -Peran, -Ringkasan)   (CQ5)
% Jika beberapa peran sama persis pada kriteria (1)-(3), yang diambil adalah id peran terkecil.
peran_paling_cocok(M, Peran, R) :-
    bandingkan_peran(M, [R|_]),
    R = ringkasan(Peran, _, _, _, _, _).

% skill_wajib(+Peran, -Daftar): skill wajib sebuah peran (terurut, tanpa duplikat).
skill_wajib(Peran, Daftar) :-
    findall(S, membutuhkan(Peran, S, _, wajib), D0),
    sort(D0, Daftar).

% whatif(+M, +PeranAsal, +PeranBaru, -Hasil)
%   Hasil = whatif(RingkasanAsal, RingkasanBaru, Selisih, HanyaBaru, HanyaAsal)
%   Selisih    NBelum peran baru dikurangi NBelum peran asal (negatif = peran baru lebih dekat)
%   HanyaBaru  skill wajib yang hanya diminta peran baru
%   HanyaAsal  skill wajib peran asal yang tidak diminta peran baru
whatif(M, Asal, Baru, whatif(RA, RB, Selisih, HanyaBaru, HanyaAsal)) :-
    ringkasan_peran(M, Asal, RA),
    ringkasan_peran(M, Baru, RB),
    RA = ringkasan(_, _, NA, _, _, _),
    RB = ringkasan(_, _, NB, _, _, _),
    Selisih is NB - NA,
    skill_wajib(Asal, SA),
    skill_wajib(Baru, SB),
    subtract(SB, SA, HanyaBaru),
    subtract(SA, SB, HanyaAsal).

% ============================================================
% R6. Jejak penjelasan (terstruktur)
% ============================================================

% --- R1: status skill ---
% jelaskan_skill(+M, +Skill, -Penjelasan)
jelaskan_skill(M, Skill, penjelasan(status_skill(M, Skill, St), r1, Premis)) :-
    status_skill(M, Skill, St),
    premis_skill(St, M, Skill, Premis).

premis_skill(dikuasai(L, MK), M, Skill,
             [ fakta(lulus(M, MK, N)),
               fakta(nilai_level(N, LN)),
               fakta(mengajarkan(MK, Skill, Aj)),
               hasil(level(Skill) = min(LN, Aj)),
               hasil(level_tertinggi_di_antara(Semua)) ]) :-
    lulus(M, MK, N),
    nilai_level(N, LN),
    mengajarkan(MK, Skill, Aj),
    L =:= min(LN, Aj),
    !,
    findall(K-L2, level_dari_mk(M, Skill, K, L2), Semua).
premis_skill(belum_lulus, M, Skill, Premis) :-
    mk_pengajar(Skill, MKs),
    findall(fakta(mengajarkan(K, Skill, Aj)), ( member(K, MKs), mengajarkan(K, Skill, Aj) ), Ajar),
    findall(P, ( member(K, MKs), premis_tidak_lulus(M, K, P) ), Tidak),
    append(Ajar, Tidak, Premis).
premis_skill(tidak_diketahui, _, Skill, [tidak_ada(mengajarkan(_, Skill, _))]).

% Nilai E tercatat di transkrip tetapi tidak lulus; selain itu MK memang tidak ada di transkrip.
premis_tidak_lulus(M, K, fakta(lulus(M, K, e))) :- lulus(M, K, e), !.
premis_tidak_lulus(M, K, tidak_ada(lulus(M, K, _))).

mk_pengajar(Skill, MKs) :-
    findall(K, mengajarkan(K, Skill, _), K0),
    sort(K0, MKs).

% --- R2: gap satu skill wajib ---
% jelaskan_gap(+M, +Peran, ?Skill, -Penjelasan)
jelaskan_gap(M, Peran, Skill,
             penjelasan(gap(M, Peran, Skill, Min, H), r2,
                        [ fakta(membutuhkan(Peran, Skill, Min, wajib)), sub(PS), hasil(Banding) ])) :-
    gap(M, Peran, Skill, Min, H),
    jelaskan_skill(M, Skill, PS),
    perbandingan(H, Min, Banding).

perbandingan(terpenuhi(L, _), Min, L >= Min).
perbandingan(kurang(L, _),    Min, L < Min).
perbandingan(belum_lulus,     _,   tanpa_level(belum_lulus)).
perbandingan(tidak_diketahui, _,   tanpa_level(data_belum_tersedia)).

% --- R3: kesiapan ---
% jelaskan_kesiapan(+M, +Peran, -Penjelasan)
jelaskan_kesiapan(M, Peran, penjelasan(kesiapan(M, Peran, St), r3, Premis)) :-
    kesiapan(M, Peran, St),
    jumlah_kurang(M, Peran, N),
    skill_wajib(Peran, Skills),
    findall(sub(P), ( member(S, Skills), jelaskan_gap(M, Peran, S, P) ), Subs),
    append(Subs, [ hasil(jumlah_belum_terpenuhi(N)),
                   hasil(ambang('0 = siap, 1-2 = hampir, lebih dari 2 = belum')) ], Premis).

% --- R4: rekomendasi atau penolakan satu MK (CQ6) ---
% jelaskan_rekomendasi(+M, +Peran, +MK, -Penjelasan)
%   Kesimpulan = direkomendasikan(M, Peran, MK)
%              | ditolak(M, Peran, MK, Alasan)
%              | tidak_direkomendasikan(M, Peran, MK, sudah_lulus | tidak_menutup_gap_wajib)
jelaskan_rekomendasi(M, Peran, MK, penjelasan(Kesimpulan, r4, Premis)) :-
    matakuliah(MK, _, _, _, _),
    rekomendasi(M, Peran, Rek, Ditolak),
    batas_sks(M, Batas),
    (   member(rek(MK, SKS, Sk), Rek)
    ->  Kesimpulan = direkomendasikan(M, Peran, MK),
        total_sampai(MK, Rek, Total),
        premis_menutup(M, Peran, MK, Sk, PTutup),
        premis_prasyarat(M, MK, PPra),
        premis_batas(M, Batas, PBatas),
        append([PTutup, PPra, PBatas,
                [hasil(sks(MK, SKS)), hasil(total_sks(Total) =< batas(Batas))]], Premis)
    ;   member(ditolak(MK, Alasan), Ditolak)
    ->  Kesimpulan = ditolak(M, Peran, MK, Alasan),
        kandidat(M, Peran, MK, Sk),
        premis_menutup(M, Peran, MK, Sk, PTutup),
        premis_penolakan(Alasan, M, MK, Batas, PTolak),
        append(PTutup, PTolak, Premis)
    ;   lulus(M, MK, N), N \== e
    ->  Kesimpulan = tidak_direkomendasikan(M, Peran, MK, sudah_lulus),
        Premis = [fakta(lulus(M, MK, N))]
    ;   Kesimpulan = tidak_direkomendasikan(M, Peran, MK, tidak_menutup_gap_wajib),
        premis_tidak_menutup(M, Peran, MK, Premis)
    ).

% Skill wajib yang ditutup MK: kebutuhan peran, pemetaan MK, dan gap yang masih terbuka.
premis_menutup(M, Peran, MK, Skills, Premis) :-
    findall(X,
            ( member(S, Skills),
              membutuhkan(Peran, S, Min, wajib),
              mengajarkan(MK, S, Aj),
              gap(M, Peran, S, Min, H),
              member(X, [ fakta(membutuhkan(Peran, S, Min, wajib)),
                          fakta(mengajarkan(MK, S, Aj)),
                          hasil(gap_terbuka(S, H)) ]) ),
            Premis).

% Prasyarat MK dan bukti kelulusannya. Prasyarat asumsi kelompok tampil sebagai fakta prasyarat_asumsi/2.
premis_prasyarat(M, MK, Premis) :-
    findall(P, prasyarat_berlaku(MK, P), Ps0),
    sort(Ps0, Ps),
    (   Ps == []
    ->  Premis = [tidak_ada(prasyarat_berlaku(MK, _))]
    ;   findall(X,
                ( member(P, Ps),
                  fakta_prasyarat(MK, P, FP),
                  bukti_prasyarat(M, P, B),
                  member(X, [fakta(FP), B]) ),
                Premis)
    ).

fakta_prasyarat(MK, P, prasyarat(MK, P))        :- prasyarat(MK, P), !.
fakta_prasyarat(MK, P, prasyarat_asumsi(MK, P)) :- prasyarat_asumsi(MK, P).

bukti_prasyarat(M, P, fakta(lulus(M, P, N))) :- lulus(M, P, N), nilai_memenuhi_prasyarat(N), !.
bukti_prasyarat(M, P, B) :- premis_tidak_lulus(M, P, B).

% Asal batas SKS: Pasal 51 (semester dan IPS) atau angka tetap.
premis_batas(M, Batas, [ fakta(semester_berjalan(M, Sem)), fakta(ips_terakhir(M, IPS)),
                         fakta(batas_sks_pasal51(Sem, IPS, Batas)) ]) :-
    mode_batas_sks(pasal51),
    semester_berjalan(M, Sem),
    ips_terakhir(M, IPS),
    !.
premis_batas(_, Batas, [fakta(batas_sks_tetap(Batas))]).

premis_penolakan([], _, _, _, []).
premis_penolakan([A|As], M, MK, Batas, Premis) :-
    premis_satu_alasan(A, M, MK, Batas, P1),
    premis_penolakan(As, M, MK, Batas, P2),
    append(P1, P2, Premis).

premis_satu_alasan(prasyarat_belum_lulus(Belum), M, MK, _, Premis) :-
    findall(X,
            ( member(P, Belum),
              fakta_prasyarat(MK, P, FP),
              premis_tidak_lulus(M, P, B),
              member(X, [fakta(FP), B]) ),
            Premis).
premis_satu_alasan(melebihi_batas_sks(Total, Batas), M, _, _, Premis) :-
    premis_batas(M, Batas, PB),
    append(PB, [hasil(total_sks(Total) > batas(Batas))], Premis).

% MK yang tidak menutup gap wajib: tampilkan skill yang diajarkannya (jika ada).
premis_tidak_menutup(M, Peran, MK, Premis) :-
    findall(S, mengajarkan(MK, S, _), S0),
    sort(S0, Ss),
    (   Ss == []
    ->  Premis = [tidak_ada(mengajarkan(MK, _, _))]
    ;   findall(X,
                ( member(S, Ss),
                  mengajarkan(MK, S, Aj),
                  status_untuk_peran(M, Peran, S, St),
                  member(X, [fakta(mengajarkan(MK, S, Aj)), hasil(St)]) ),
                Premis)
    ).

status_untuk_peran(M, Peran, S, gap_tidak_terbuka(S, H)) :-
    gap(M, Peran, S, _, H), !.
status_untuk_peran(_, Peran, S, bukan_skill_wajib(Peran, S)).

% total SKS rekomendasi sampai dan termasuk MK (urutan pemilihan R4).
total_sampai(MK, Rek, Total) :-
    append(Awal, [rek(MK, SKS, _)|_], Rek),
    !,
    aggregate_all(sum(S), member(rek(_, S, _), Awal), T0),
    Total is T0 + SKS.

% ============================================================
% R6. Penjelasan sebagai kalimat
% ============================================================
nama_skill(S, N) :- skill(S, N, _), !.
nama_skill(S, S).
nama_mk(K, Teks) :- matakuliah(K, N, _, _, _), !, format(atom(Teks), "~w (~w)", [N, K]).
nama_mk(K, K).
nama_peran(P, N) :- peran(P, N), !.
nama_peran(P, P).
huruf(N, H) :- upcase_atom(N, H).

gabung([], '-').
gabung([X], X) :- !.
gabung(Xs, Teks) :-
    append(Awal, [Akhir], Xs),
    atomic_list_concat(Awal, ', ', A),
    format(atom(Teks), "~w dan ~w", [A, Akhir]).

nama_mk_semua(Ks, Teks) :- maplist(nama_mk, Ks, Ns), gabung(Ns, Teks).
nama_skill_semua(Ss, Teks) :- maplist(nama_skill, Ss, Ns), gabung(Ns, Teks).

% kalimat_skill(+M, +Skill, -Teks)   (CQ1 beserta alasannya)
kalimat_skill(M, Skill, Teks) :-
    status_skill(M, Skill, St),
    nama_skill(Skill, NS),
    kalimat_skill_(St, M, Skill, NS, Teks).

kalimat_skill_(dikuasai(L, MK), M, _, NS, Teks) :-
    lulus(M, MK, N), huruf(N, H), nama_mk(MK, NM),
    (   L =:= 0
    ->  format(atom(Teks), "~w dikuasai pada level 0: ~w lulus dengan nilai ~w, cukup untuk prasyarat tetapi tidak menghasilkan level skill.", [NS, NM, H])
    ;   format(atom(Teks), "~w dikuasai pada level ~w: ~w lulus dengan nilai ~w (nilai tertinggi di antara mata kuliah pengajarnya).", [NS, L, NM, H])
    ).
kalimat_skill_(belum_lulus, _, Skill, NS, Teks) :-
    mk_pengajar(Skill, MKs), nama_mk_semua(MKs, NM),
    format(atom(Teks), "~w belum lulus: skill ini diajarkan oleh ~w, tetapi belum ada yang lulus di transkrip.", [NS, NM]).
kalimat_skill_(tidak_diketahui, _, _, NS, Teks) :-
    format(atom(Teks), "~w berstatus data belum tersedia: belum ada mata kuliah di knowledge base yang mengajarkannya.", [NS]).

% kalimat_kesiapan(+M, +Peran, -Teks)   (CQ3 beserta alasannya)
kalimat_kesiapan(M, Peran, Teks) :-
    ringkasan_peran(M, Peran, ringkasan(_, St, N, NTd, _, _)),
    nama_peran(Peran, NP),
    skill_belum_terpenuhi(M, Peran, Belum),
    findall(T, ( member(S-H, Belum), nama_skill(S, NS), label_gap(H, LH),
                 format(atom(T), "~w (~w)", [NS, LH]) ), Ts),
    (   N =:= 0
    ->  format(atom(Teks), "Status kesiapan untuk ~w: siap, karena semua skill wajib sudah terpenuhi.", [NP])
    ;   gabung(Ts, Daftar),
        format(atom(T1), "Status kesiapan untuk ~w: ~w, karena ~w skill wajib belum terpenuhi: ~w. Aturan: 0 = siap, 1-2 = hampir, lebih dari 2 = belum.", [NP, St, N, Daftar]),
        (   NTd > 0
        ->  format(atom(T2), " Sebanyak ~w di antaranya berstatus data belum tersedia, jadi status ini dapat berubah setelah pemetaan mata kuliah lengkap.", [NTd]),
            atom_concat(T1, T2, Teks)
        ;   Teks = T1
        )
    ).

label_gap(kurang(L, _), T)  :- format(atom(T), "baru level ~w", [L]).
label_gap(belum_lulus, 'belum lulus').
label_gap(tidak_diketahui, 'data belum tersedia').
label_gap(terpenuhi(L, _), T) :- format(atom(T), "terpenuhi level ~w", [L]).

% kalimat_rekomendasi(+M, +Peran, +MK, -Teks)   (CQ4 dan CQ6 beserta alasannya)
kalimat_rekomendasi(M, Peran, MK, Teks) :-
    jelaskan_rekomendasi(M, Peran, MK, penjelasan(Kesimpulan, r4, _)),
    nama_mk(MK, NM),
    nama_peran(Peran, NP),
    kalimat_rek_(Kesimpulan, M, Peran, MK, NM, NP, Teks).

kalimat_rek_(direkomendasikan(_, _, _), M, Peran, MK, NM, NP, Teks) :-
    rekomendasi(M, Peran, Rek, _),
    member(rek(MK, _, Sk), Rek),
    findall(T, ( member(S, Sk), membutuhkan(Peran, S, Min, wajib), nama_skill(S, NS),
                 format(atom(T), "~w level ~w", [NS, Min]) ), Ts),
    gabung(Ts, Butuh),
    teks_prasyarat(M, MK, TP),
    batas_sks(M, B), total_sampai(MK, Rek, Total),
    format(atom(Teks), "~w direkomendasikan karena peran ~w mewajibkan ~w, mata kuliah ini mengajarkannya, ~w, dan total ~w SKS masih dalam batas ~w SKS.",
           [NM, NP, Butuh, TP, Total, B]).
kalimat_rek_(ditolak(_, _, _, Alasan), M, Peran, MK, NM, _, Teks) :-
    kandidat(M, Peran, MK, Sk), nama_skill_semua(Sk, NS),
    findall(T, ( member(A, Alasan), teks_alasan(A, MK, T) ), Ts),
    gabung(Ts, TA),
    format(atom(Teks), "~w tidak direkomendasikan walaupun mengajarkan ~w, karena ~w.", [NM, NS, TA]).
kalimat_rek_(tidak_direkomendasikan(_, _, _, sudah_lulus), M, _, MK, NM, _, Teks) :-
    lulus(M, MK, N), huruf(N, H),
    format(atom(Teks), "~w tidak direkomendasikan karena sudah lulus dengan nilai ~w.", [NM, H]).
kalimat_rek_(tidak_direkomendasikan(_, _, _, tidak_menutup_gap_wajib), _, _, _, NM, NP, Teks) :-
    format(atom(Teks), "~w tidak direkomendasikan karena tidak mengajarkan skill wajib ~w yang masih kurang.", [NM, NP]).

teks_prasyarat(M, MK, Teks) :-
    findall(P, prasyarat_berlaku(MK, P), Ps0), sort(Ps0, Ps),
    (   Ps == []
    ->  Teks = 'tidak ada prasyarat'
    ;   findall(T, ( member(P, Ps), lulus(M, P, N), huruf(N, H), matakuliah(P, NP, _, _, _),
                     format(atom(T), "~w (~w, nilai ~w)", [NP, P, H]) ), Ts),
        gabung(Ts, D),
        (   member(P, Ps), prasyarat_asumsi(MK, P)
        ->  format(atom(Teks), "prasyarat ~w sudah lulus (sebagian prasyarat adalah asumsi kelompok)", [D])
        ;   format(atom(Teks), "prasyarat ~w sudah lulus", [D])
        )
    ).

teks_alasan(prasyarat_belum_lulus(Ps), MK, Teks) :-
    nama_mk_semua(Ps, NP),
    (   member(P, Ps), prasyarat_asumsi(MK, P)
    ->  format(atom(Teks), "prasyarat ~w belum lulus (prasyarat ini asumsi kelompok)", [NP])
    ;   format(atom(Teks), "prasyarat ~w belum lulus", [NP])
    ).
teks_alasan(melebihi_batas_sks(Total, Batas), _, Teks) :-
    format(atom(Teks), "total SKS akan menjadi ~w, melebihi batas ~w SKS", [Total, Batas]).

% ============================================================
% Keluaran teks
% ============================================================
% cetak_penjelasan(+Penjelasan): cetak pohon jejak aturan dan fakta.
cetak_penjelasan(P) :- cetak_penjelasan(P, 0).

cetak_penjelasan(penjelasan(K, Aturan, Premis), I) :-
    upcase_atom(Aturan, A),
    tab(I), format("[~w] ~w~n", [A, K]),
    I2 is I + 4,
    forall(member(X, Premis), cetak_premis(X, I2)).

cetak_premis(sub(P), I)       :- !, cetak_penjelasan(P, I).
cetak_premis(fakta(F), I)     :- !, tab(I), write('fakta: '), tulis_term(F), nl.
cetak_premis(tidak_ada(F), I) :- !, tab(I), write('tidak ada fakta: '), tulis_term(F), nl.
cetak_premis(hasil(H), I)     :- !, tab(I), write('hasil: '), tulis_term(H), nl.
cetak_premis(X, I)            :- tab(I), tulis_term(X), nl.

% Variabel bebas (mis. pada tidak_ada/1) dicetak sebagai _ supaya mudah dibaca.
tulis_term(T) :-
    copy_term(T, C),
    term_variables(C, Vs),
    maplist(=('_'), Vs),
    write(C).

% laporan_penjelasan(+M, +Peran): laporan lengkap R1-R4 dalam bentuk kalimat.
laporan_penjelasan(_, Peran) :-
    \+ peran_terdaftar(Peran),
    !,
    format("Peran ~w tidak terdaftar di knowledge base.~n", [Peran]).
laporan_penjelasan(M, Peran) :-
    nama_peran(Peran, NP),
    format("Penjelasan untuk mahasiswa ~w, target ~w~n~n", [M, NP]),
    format("Skill wajib (R1, R2):~n"),
    skill_wajib(Peran, Ws),
    forall(member(S, Ws), ( kalimat_skill(M, S, T), format("  - ~w~n", [T]) )),
    findall(S, membutuhkan(Peran, S, _, preferensi), Ps0), sort(Ps0, Ps),
    (   Ps == [] -> true
    ;   format("Skill preferensi:~n"),
        forall(member(S, Ps), ( kalimat_skill(M, S, T), format("  - ~w~n", [T]) ))
    ),
    kalimat_kesiapan(M, Peran, TK),
    format("~nKesiapan (R3):~n  ~w~n", [TK]),
    rekomendasi(M, Peran, Rek, Ditolak),
    format("~nRekomendasi (R4):~n"),
    (   Rek == [] -> format("  (tidak ada mata kuliah yang dapat direkomendasikan)~n") ; true ),
    forall(member(rek(MK, _, _), Rek), ( kalimat_rekomendasi(M, Peran, MK, T), format("  + ~w~n", [T]) )),
    forall(member(ditolak(MK, _), Ditolak), ( kalimat_rekomendasi(M, Peran, MK, T), format("  - ~w~n", [T]) )).

% laporan_perbandingan(+M): R5 untuk semua peran (CQ5).
laporan_perbandingan(M) :-
    bandingkan_peran(M, Daftar),
    format("Perbandingan peran untuk mahasiswa ~w (dari yang paling cocok):~n", [M]),
    forall(nth1(I, Daftar, ringkasan(P, St, NB, NTd, NPo, NPr)),
           ( nama_peran(P, NP),
             format("  ~w. ~w: ~w, ~w skill wajib belum terpenuhi (~w data belum tersedia), preferensi terpenuhi ~w/~w~n",
                    [I, NP, St, NB, NTd, NPo, NPr]) )),
    (   Daftar = [ringkasan(P1, _, _, NTd1, _, _)|_]
    ->  nama_peran(P1, NP1),
        format("Peran paling cocok: ~w.~n", [NP1]),
        (   NTd1 > 0
        ->  format("Catatan: ~w skill wajib peran ini berstatus data belum tersedia, jadi peringkat dapat berubah setelah pemetaan lengkap.~n", [NTd1])
        ;   true )
    ;   format("Belum ada peran di knowledge base.~n")
    ).

% laporan_whatif(+M, +PeranAsal, +PeranBaru): R5 untuk satu pergantian peran.
laporan_whatif(M, Asal, Baru) :-
    (   \+ peran_terdaftar(Asal) -> format("Peran ~w tidak terdaftar di knowledge base.~n", [Asal])
    ;   \+ peran_terdaftar(Baru) -> format("Peran ~w tidak terdaftar di knowledge base.~n", [Baru])
    ;   whatif(M, Asal, Baru, whatif(ringkasan(_, SA, NA, _, _, _), ringkasan(_, SB, NB, _, _, _), D, HB, HA)),
        nama_peran(Asal, NPA), nama_peran(Baru, NPB),
        format("What-if mahasiswa ~w: ~w -> ~w~n", [M, NPA, NPB]),
        format("  ~w: ~w (~w skill wajib belum terpenuhi)~n", [NPA, SA, NA]),
        format("  ~w: ~w (~w skill wajib belum terpenuhi)~n", [NPB, SB, NB]),
        (   D < 0 -> AbsD is -D, format("  ~w lebih dekat (~w skill wajib lebih sedikit).~n", [NPB, AbsD])
        ;   D > 0 -> format("  ~w lebih jauh (~w skill wajib lebih banyak).~n", [NPB, D])
        ;   format("  Jumlah skill wajib yang belum terpenuhi sama.~n")
        ),
        nama_skill_semua(HB, THB), nama_skill_semua(HA, THA),
        format("  Skill wajib yang hanya diminta ~w: ~w~n", [NPB, THB]),
        format("  Skill wajib ~w yang tidak lagi diminta: ~w~n~n", [NPA, THA]),
        laporan_penjelasan(M, Baru)
    ).
