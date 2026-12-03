% tests/cek_konsistensi.pl
% Pemeriksaan konsistensi data kurikulum, prasyarat, dan transkrip M-001.
% Jalankan dari akar repo:   swipl -q -g run -t halt tests/cek_konsistensi.pl

:- prolog_load_context(directory, D), atom_concat(D, '/../load.pl', F), consult(F).

:- dynamic gagal/1.

cek(Nama, Goal) :-
    (   \+ \+ catch(Goal, E, (format("  ERROR ~w: ~q~n", [Nama, E]), fail))
    ->  format("PASS  ~w~n", [Nama])
    ;   format("FAIL  ~w~n", [Nama]), assertz(gagal(Nama))
    ).

semua_kode(L) :- findall(K, matakuliah(K,_,_,_,_), L).
sks_semester(Sem, Total) :- findall(S, matakuliah(_,_,S,Sem,_), L), sum_list(L, Total).
sks_lulus(M, Total) :- findall(S, (lulus(M,K,_), matakuliah(K,_,S,_,_)), L), sum_list(L, Total).
sem_mk(K, S) :- matakuliah(K,_,_,S,_).

run :-
    cek('kode mata kuliah unik', (semua_kode(L), sort(L, U), length(L, N), length(U, N))),
    cek('semua kode prasyarat ada di kurikulum',
        \+ ( prasyarat_berlaku(M, P), ( \+ matakuliah(M,_,_,_,_) ; \+ matakuliah(P,_,_,_,_) ) )),
    cek('semester prasyarat lebih awal dari semester MK (tidak ada siklus)',
        \+ ( prasyarat_berlaku(M, P), sem_mk(M, SM), sem_mk(P, SP), SP >= SM )),
    forall(member(Sem-Tot, [1-17, 2-19, 3-21, 4-20, 5-60, 6-104, 7-83, 8-5]),
        (   format(atom(Label), 'total SKS semester ~w = ~w (sama dengan total di halaman ITS)', [Sem, Tot]),
            cek(Label, (sks_semester(Sem, T), T =:= Tot)))),
    cek('jumlah mata kuliah = 111', (semua_kode(L2), length(L2, 111))),
    cek('jumlah fakta prasyarat kutipan = 51', (aggregate_all(count, prasyarat(_,_), 51))),
    cek('Keamanan Informasi (ef234502) butuh Jaringan Komputer (ef234303)', prasyarat(ef234502, ef234303)),
    cek('Keamanan Aplikasi (ef234607) butuh Sistem Operasi dan Organisasi Komputer',
        (prasyarat(ef234607, ef234202), prasyarat(ef234607, ef234203))),
    cek('Konstruksi Perangkat Lunak (er234402) butuh Perancangan Perangkat Lunak (er234301)', prasyarat(er234402, er234301)),
    cek('Komputasi Awan: tidak ada prasyarat kutipan, ada asumsi Sistem Operasi',
        (\+ prasyarat(ef234704, _), prasyarat_asumsi(ef234704, ef234202), status_prasyarat(ef234704, ef234202, asumsi))),
    cek('normalisasi kode EF4201 -> ef234201', (normalisasi_kode('EF4201', K1), K1 == ef234201)),
    cek('normalisasi kode SM4201 -> sm234201', (normalisasi_kode('SM4201', K2), K2 == sm234201)),
    cek('normalisasi kode EF234201 tetap', (normalisasi_kode('EF234201', K3), K3 == ef234201)),
    cek('M-001: semua MK lulus ada di kurikulum', \+ (lulus(m001, K, _), \+ matakuliah(K,_,_,_,_))),
    cek('M-001: semua nilai valid', \+ (lulus(m001, _, N), \+ nilai_valid(N))),
    cek('M-001: SKS lulus = 69', (sks_lulus(m001, T69), T69 =:= 69)),
    cek('M-001: tiap MK lulus memenuhi prasyaratnya sendiri',
        \+ ( lulus(m001, K, _), prasyarat_berlaku(K, P),
             \+ ( lulus(m001, P, NP), nilai_memenuhi_prasyarat(NP) ) )),
    cek('nilai D bernilai level 0', nilai_level(d, 0)),
    cek('nilai E tidak punya level', \+ nilai_level(e, _)),
    cek('batas SKS Pasal 51: sem 5, IPS 3,14 = 22', (batas_sks_pasal51(5, 3.14, B), B =:= 22)),
    cek('batas SKS Pasal 51: sem 2 = 20', (batas_sks_pasal51(2, 1.0, B2), B2 =:= 20)),
    cek('batas SKS Pasal 51: IPS 3,50 = 24 dan IPS 2,49 = 18',
        (batas_sks_pasal51(4, 3.50, B3), B3 =:= 24, batas_sks_pasal51(4, 2.49, B4), B4 =:= 18)),
    (   gagal(_) -> aggregate_all(count, gagal(_), C), format("~n~w pemeriksaan GAGAL~n", [C]), halt(1)
    ;   format("~nSemua pemeriksaan lulus~n") ).
