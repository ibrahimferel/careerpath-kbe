% src/kode.pl
% Normalisasi kode mata kuliah. Halaman prasyarat ITS memakai format lama (EF4201),
% halaman kurikulum memakai format baru (EF234201). KB memakai format baru, huruf kecil.
%
%   ?- normalisasi_kode('EF4201', K).      K = ef234201.
%   ?- normalisasi_kode('SM4201', K).      K = sm234201.
%   ?- normalisasi_kode('EF234201', K).    K = ef234201.

normalisasi_kode(Lama, Baru) :-
    downcase_atom(Lama, L),
    sub_atom(L, 0, 2, _, Prefix),
    sub_atom(L, 2, _, 0, Digit),
    atom_length(Digit, Len),
    (   Len =:= 4
    ->  atomic_list_concat([Prefix, '23', Digit], Baru)
    ;   Len =:= 6
    ->  Baru = L
    ).
