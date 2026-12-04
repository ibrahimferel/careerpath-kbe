% kb/mengajarkan.pl   (PENANGGUNG JAWAB: Raynald)
% mengajarkan(KodeMK, IdSkill, LevelAjar).
%   Keputusan: LevelAjar selalu 3 (kedalaman penuh), sehingga level mahasiswa hanya ditentukan nilai.
%   Sumber: Module Handbook Bachelor of Informatics Program ITS. Status: penilaian kelompok (belum divalidasi).
% Contoh bentuk:
%   mengajarkan(ef234104, sql, 3).
:- multifile mengajarkan/3.
:- dynamic mengajarkan/3.
