% load.pl  -- memuat seluruh knowledge base.
% Pakai:  swipl load.pl     lalu coba:  ?- prasyarat_berlaku(ef234502, P).

:- ensure_loaded('src/load_dasar').
:- consult('kb/skill').
:- consult('kb/peran').
:- consult('kb/mengajarkan').
