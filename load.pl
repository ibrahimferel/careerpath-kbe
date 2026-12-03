% load.pl  -- memuat seluruh knowledge base.
% Pakai:  swipl load.pl     lalu coba:  ?- prasyarat_berlaku(ef234502, P).

:- consult('src/kode').
:- consult('kb/nilai').
:- consult('kb/matakuliah').
:- consult('kb/prasyarat').
:- consult('kb/batas_sks').
:- consult('kb/skill').
:- consult('kb/peran').
:- consult('kb/mengajarkan').
:- consult('kb/transkrip/m001').
% Aturan inferensi R1-R6 akan ditambahkan di rules/ (langkah berikutnya).
