% load_contoh.pl -- memuat KB + fakta contoh sementara (untuk mencoba aturan sebelum data final masuk).
% Pakai:  swipl load_contoh.pl
%   ?- laporan(m001, backend).
%   ?- laporan(m001, data_ml).

:- ensure_loaded('src/load_dasar').
:- consult('kb/contoh/contoh_sementara').
