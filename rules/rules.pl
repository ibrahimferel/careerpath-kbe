% rules/rules.pl
% Aturan inferensi R1-R4 (rantai penalaran utama). R5 (what-if peran) dan R6 (jejak penjelasan) menyusul.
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
% Laporan teks sederhana (untuk uji cepat; jejak penjelasan lengkap = R6)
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
