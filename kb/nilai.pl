% kb/nilai.pl
% Skala nilai huruf ITS dan konversinya ke level skill.
%   Sumber skala: Certification Grading System ITS (2026) dan Peraturan Rektor ITS 33/2025 (lihat proposal Tabel 7).
%   Status konversi level: KEPUTUSAN KELOMPOK (bukan dari ITS): A/AB = 3, B/BC = 2, C = 1, D = 0 (disepakati 3 Des 2026).
%   Nilai E dan mata kuliah tanpa nilai: tidak menghasilkan level (tidak lulus / tidak diketahui).

nilai_valid(a).  nilai_valid(ab). nilai_valid(b).  nilai_valid(bc).
nilai_valid(c).  nilai_valid(d).  nilai_valid(e).

% nilai_level(Nilai, Level): level skill yang dihasilkan sebuah nilai.
nilai_level(a,  3).
nilai_level(ab, 3).
nilai_level(b,  2).
nilai_level(bc, 2).
nilai_level(c,  1).
nilai_level(d,  0).        % D cukup untuk prasyarat, tetapi tidak menghasilkan level skill.

% Nilai yang memenuhi syarat prasyarat (minimal D, Pasal 70 ayat 1 Peraturan Rektor 33/2025).
nilai_memenuhi_prasyarat(N) :- member(N, [a, ab, b, bc, c, d]).
