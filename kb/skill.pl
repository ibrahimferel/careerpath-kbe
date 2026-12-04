% kb/skill.pl   (PENANGGUNG JAWAB: Farel)
% skill(IdSkill, Nama, Sumber).
%   Sumber: unit SKKNI/BSSN (mis. skkni282_J620100_020_02), esco, onet, penilaian_kelompok, atau dummy.
% Satu kosakata skill untuk seluruh KB. Contoh bentuk:
%   skill(sql, 'SQL dan akses basis data', skkni282_J620100_020_02).
:- multifile skill/3.
:- dynamic skill/3.
