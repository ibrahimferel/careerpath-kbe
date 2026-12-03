% kb/batas_sks.pl
% Batas SKS yang boleh diambil dalam satu semester.
%   Sumber: Pasal 51 Peraturan Rektor ITS Nomor 33 Tahun 2025 (lihat proposal Tabel 3).
%   Status: Pasal 51 = kutipan; batas_sks_tetap/1 = opsi cadangan kelompok jika Pasal 51 terlalu rumit.

% batas_sks_pasal51(Semester, IPS, Batas)
batas_sks_pasal51(Semester, _, 20) :- Semester =< 2.
batas_sks_pasal51(Semester, IPS, Batas) :-
    Semester >= 3,
    (   IPS < 2.50 -> Batas = 18
    ;   IPS < 3.00 -> Batas = 20
    ;   IPS < 3.50 -> Batas = 22
    ;   Batas = 24
    ).

% Opsi cadangan: satu angka tetap.
batas_sks_tetap(20).
