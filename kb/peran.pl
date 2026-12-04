% kb/peran.pl   (PENANGGUNG JAWAB: Farel)
% peran(IdPeran, Nama).
% membutuhkan(IdPeran, IdSkill, LevelMin, Kategori).   Kategori = wajib | preferensi. LevelMin = 1..3
%   Fakta Front-end berstatus dummy (tandai pada komentar) sampai ESCO/O*NET diekstraksi.
% Contoh bentuk:
%   peran(backend, 'Backend Developer').
%   membutuhkan(backend, sql, 2, wajib).
:- multifile peran/2, membutuhkan/4.
:- dynamic peran/2, membutuhkan/4.
