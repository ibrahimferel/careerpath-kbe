% kb/transkrip/m001.pl
% Transkrip FIKTIF Mahasiswa M-001 (Lampiran A proposal). Bukan data mahasiswa asli.
% Struktur mengikuti transkrip resmi myITS; nilai berupa huruf. EF234102 diulang (E 2024, BC 2025): nilai terakhir dipakai.
%   Status: data fiktif untuk pengujian.

:- multifile lulus/3, mahasiswa/3, semester_berjalan/2, ips_terakhir/2.
:- dynamic lulus/3, mahasiswa/3, semester_berjalan/2, ips_terakhir/2.
:- discontiguous lulus/3.

% mahasiswa(Id, Nama, NRP).
mahasiswa(m001, 'Mahasiswa Fiktif M-001', '5025999001').
semester_berjalan(m001, 5).
% PERHATIAN: IPS per semester belum ada. Angka di bawah memakai IP Tahap Sarjana 3,14 sebagai pendekatan
% untuk menguji batas SKS Pasal 51 (IPK 3,03; SKS lulus 69).
ips_terakhir(m001, 3.14).

% lulus(Mahasiswa, MK, Nilai): nilai terakhir.
% --- Tahap Persiapan ---
lulus(m001, ef234101, b).
lulus(m001, ef234102, bc).
lulus(m001, ef234103, bc).
lulus(m001, ef234104, ab).
lulus(m001, sm234101, b).
lulus(m001, ee234101, a).
lulus(m001, ef234201, b).
lulus(m001, ef234202, bc).
lulus(m001, ef234203, b).
lulus(m001, ef234204, c).
lulus(m001, sm234201, ab).
% --- Tahap Sarjana ---
lulus(m001, ef234301, ab).
lulus(m001, ef234302, b).
lulus(m001, ef234303, bc).
lulus(m001, ef234304, b).
lulus(m001, ef234305, ab).
lulus(m001, ef234307, a).
lulus(m001, ek234201, b).
lulus(m001, ef234401, ab).
lulus(m001, ef234402, c).
lulus(m001, ef234404, a).
lulus(m001, ef234406, b).
