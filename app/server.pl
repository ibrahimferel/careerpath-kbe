:- module(server, [mulai/2, berhenti/1]).

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_cors)).
:- use_module(library(settings)).
:- use_module(library(http/http_client), [http_read_data/3]).
:- use_module(library(http/http_json)).
:- use_module(library(http/json), [json_read_dict/2]).
:- use_module(library(gensym)).
:- use_module(cq).

:- set_setting_default(http:cors, ['http://localhost:5173', 'http://127.0.0.1:5173',
                                   'http://localhost:3000', 'http://127.0.0.1:3000']).

:- prolog_load_context(directory, D), assertz(direktori_aplikasi(D)).

:- http_handler(root(.), berkas('index.html'), [method(get)]).
:- http_handler(root('style.css'), berkas('style.css'), [method(get)]).
:- http_handler(root('app.js'), berkas('app.js'), [method(get)]).
:- http_handler(root(api/katalog), api(get, katalog), []).
:- http_handler(root(api/contoh), api(get, contoh), []).
:- http_handler(root(api/analisis), api(post, analisis), []).
:- http_handler(root(api/alasan), api(post, alasan), []).

mulai(Mode, Port) :-
    with_mutex(careerpath_kb, muat_basis(Mode)),
    http_server(http_dispatch, [port('127.0.0.1':Port)]).

berhenti(Port) :-
    http_stop_server(Port, []).

loader(contoh, Path) :- berkas_basis('../load_contoh.pl', Path).
loader(final, Path) :- berkas_basis('../load.pl', Path).

berkas_basis(Relatif, Path) :-
    direktori_aplikasi(D),
    absolute_file_name(Relatif, Path, [relative_to(D), access(read)]).

muat_basis(Mode) :-
    loader(Mode, File),
    (   loader(Lain, LainFile), Lain \== Mode, source_file(LainFile)
    ->  throw(error(permission_error(load, mode_kb, Mode), _))
    ;   load_files(user:File, [if(not_loaded)])
    ).

mode(contoh, true) :- loader(contoh, File), source_file(File), !.
mode(final, false).

berkas(Nama, Request) :-
    direktori_aplikasi(D),
    directory_file_path(D, web, Web),
    directory_file_path(Web, Nama, File),
    http_reply_file(File, [unsafe(true)], Request).

api(Metode, _, Request) :-
    memberchk(method(options), Request),
    !,
    cors_enable(Request, [methods([Metode, options]), headers([content_type])]),
    format('Cache-Control: no-store~nContent-Type: application/json~n~n{}').
api(Metode, Aksi, Request) :-
    catch((   jalankan_api(Metode, Aksi, Request, Hasil)
          ->  Status = 200
          ;   throw(error(hasil_inferensi_tidak_tersedia, _))
          ), Error, respons_error(Error, Status, Hasil)),
    cors_enable,
    format('Cache-Control: no-store~n'),
    (   Status =:= 405
    ->  upcase_atom(Metode, Allow), format('Allow: ~w~n', [Allow])
    ;   true
    ),
    reply_json_dict(Hasil, [status(Status)]).

jalankan_api(Metode, Aksi, Request, Hasil) :-
    validasi(memberchk(method(Metode), Request), 405, metode_tidak_diizinkan, 'Metode HTTP tidak sesuai.'),
    (   Metode == post
    ->  baca_json(Request, Data)
    ;   Data = _{}
    ),
    aksi(Aksi, Data, Hasil).

respons_error(api_error(Status, Kode, Pesan), Status, _{error:_{kode:Kode, pesan:Pesan}}) :- !.
respons_error(Error, 500, _{error:_{kode:internal, pesan:'Analisis gagal dijalankan.'}}) :-
    print_message(error, Error).

validasi(Goal, Status, Kode, Pesan) :-
    (   call(Goal)
    ->  true
    ;   throw(api_error(Status, Kode, Pesan))
    ).

baca_json(Request, Data) :-
    validasi((memberchk(content_type(Tipe), Request), is_json_content_type(Tipe)),
             415, tipe_konten, 'Gunakan Content-Type application/json.'),
    validasi((memberchk(content_length(Ukuran), Request), \+ memberchk(transfer_encoding(_), Request)),
             411, panjang_diperlukan, 'Sertakan Content-Length.'),
    validasi(Ukuran =< 65536, 413, permintaan_terlalu_besar, 'Batas badan permintaan adalah 64 KiB.'),
    validasi((Ukuran > 0, catch(objek_json(Request, Data), _, fail)),
             400, json_tidak_valid, 'Badan permintaan harus berupa objek JSON yang valid.').

objek_json(Request, Data) :-
    http_read_data(Request, Body, [to(string), input_encoding(utf8)]),
    setup_call_cleanup(open_string(Body, In),
                       ( json_read_dict(In, Data),
                         is_dict(Data),
                         read_string(In, _, Sisa),
                         string_codes(Sisa, Codes),
                         maplist(spasi_json, Codes) ),
                       close(In)).

spasi_json(Code) :- memberchk(Code, [9, 10, 13, 32]).

aksi(katalog, _, Hasil) :-
    mode(Mode, Sementara),
    findall(_{kode:K, nama:N, sks:SKS, semester:S, jenis:J},
            user:matakuliah(K, N, SKS, S, J), MK),
    findall(_{id:S, nama:N, sumber:Asal}, user:skill(S, N, Asal), Skills),
    findall(_{id:P, nama:N}, user:peran(P, N), Peran),
    findall(_{peran:P, skill:S, level_minimum:L, kategori:K},
            user:membutuhkan(P, S, L, K), Kebutuhan),
    findall(_{kode:K, skill:S, level_ajar:L}, user:mengajarkan(K, S, L), Pemetaan),
    findall(N, user:nilai_valid(N), Nilai),
    length(Skills, JumlahSkill),
    aggregate_all(count, (user:skill(S, _, _), \+ user:mengajarkan(_, S, _)), TanpaPemetaan),
    StatusKB = _{jumlah_skill:JumlahSkill, skill_tanpa_pemetaan:TanpaPemetaan,
                 catatan:'Skill, level minimum, dan kategori masih memuat penilaian kelompok. Peringkat dipengaruhi kelengkapan pemetaan mata kuliah.'},
    Hasil = _{mode:Mode, sementara:Sementara, mata_kuliah:MK, skill:Skills, peran:Peran, nilai:Nilai,
              kebutuhan:Kebutuhan, pemetaan:Pemetaan, status_kb:StatusKB}.
aksi(contoh, _, Hasil) :-
    profil_contoh,
    user:mahasiswa(m001, Nama, _),
    user:semester_berjalan(m001, Semester),
    user:ips_terakhir(m001, IPS),
    findall(_{kode:K, nilai:N}, user:lulus(m001, K, N), Transkrip),
    Hasil = _{id:m001, nama:Nama, semester:Semester, ips:IPS, transkrip:Transkrip}.
aksi(analisis, Data, Hasil) :-
    target(Data, target, P),
    (get_dict(target_baru, Data, _) -> target(Data, target_baru, Baru) ; Baru = null),
    data_profil(Data, Profil),
    dengan_profil(Profil, hasil_analisis(P, Baru, Hasil)).
aksi(alasan, Data, Hasil) :-
    target(Data, target, P),
    validasi((get_dict(kode, Data, Input), kode_mk(Input, K)),
             422, kode_tidak_valid, 'Kode mata kuliah tidak ditemukan di basis pengetahuan.'),
    data_profil(Data, Profil),
    dengan_profil(Profil, hasil_alasan(P, K, Hasil)).

target(Data, Field, Peran) :-
    validasi((get_dict(Field, Data, Input), string(Input), atom_string(Peran, Input),
              user:peran_terdaftar(Peran)),
             422, peran_tidak_valid, 'Pilih peran yang terdaftar di basis pengetahuan.').

profil_contoh :-
    validasi(user:mahasiswa(m001, _, _), 404, contoh_tidak_tersedia, 'Profil M-001 tidak tersedia.').

data_profil(Data, Profil) :-
    (   get_dict(profil, Data, Id)
    ->  validasi((Id == "m001", \+ get_dict(transkrip, Data, _),
                  \+ get_dict(semester, Data, _), \+ get_dict(ips, Data, _)),
                 422, profil_tidak_valid, 'Pilih M-001 atau kirim semester, IPS, dan transkrip.'),
        profil_contoh,
        Profil = contoh
    ;   validasi((get_dict(semester, Data, S), integer(S), S >= 1),
                 422, semester_tidak_valid, 'Semester harus berupa bilangan bulat positif.'),
        validasi((get_dict(ips, Data, IPS), number(IPS), IPS >= 0, IPS =< 4),
                 422, ips_tidak_valid, 'IPS harus berupa angka dari 0 sampai 4.'),
        validasi((get_dict(transkrip, Data, T), is_list(T)),
                 422, transkrip_tidak_valid, 'Transkrip harus berupa daftar mata kuliah dan nilai.'),
        maplist(baris_transkrip, T, Nilai),
        pairs_keys(Nilai, Kodes),
        sort(Kodes, Unik),
        validasi(same_length(Kodes, Unik), 422, kode_duplikat, 'Mata kuliah hanya boleh muncul sekali.'),
        Profil = manual(S, IPS, Nilai)
    ).

baris_transkrip(Item, K-N) :-
    validasi((is_dict(Item), get_dict(kode, Item, Input), kode_mk(Input, K)),
             422, kode_tidak_valid, 'Transkrip berisi kode mata kuliah yang tidak dikenal.'),
    validasi((get_dict(nilai, Item, Teks), string(Teks), normalize_space(atom(Rapi), Teks),
              downcase_atom(Rapi, N), user:nilai_valid(N)),
             422, nilai_tidak_valid, 'Transkrip berisi nilai yang tidak dikenal.').

kode_mk(Input, K) :-
    string(Input),
    normalize_space(atom(Rapi), Input),
    downcase_atom(Rapi, Teks),
    (   user:matakuliah(Teks, _, _, _, _) -> K = Teks
    ;   user:normalisasi_kode(Teks, K), user:matakuliah(K, _, _, _, _)
    ),
    !.

dengan_profil(contoh, Goal) :-
    call(Goal, m001).
dengan_profil(manual(S, IPS, Nilai), Goal) :-
    % Snapshot membuang seluruh fakta lokal, termasuk ketika Goal melempar error.
    snapshot((id_sementara(M),
              assertz(user:mahasiswa(M, 'Profil sementara', '')),
              assertz(user:semester_berjalan(M, S)),
              assertz(user:ips_terakhir(M, IPS)),
              forall(member(K-N, Nilai), assertz(user:lulus(M, K, N))),
              call(Goal, M))).

id_sementara(M) :-
    repeat,
    gensym(profil_sementara_, Calon),
    \+ user:mahasiswa(Calon, _, _),
    \+ user:semester_berjalan(Calon, _),
    \+ user:ips_terakhir(Calon, _),
    \+ user:lulus(Calon, _, _),
    !,
    M = Calon.

hasil_analisis(P, Baru, Hasil, M) :-
    cq1(M, Skill),
    cq2(M, P, Gap),
    cq3(M, P, Kesiapan),
    cq4(M, P, Rekomendasi),
    cq5(M, Perbandingan),
    (Baru == null -> WhatIf = null ; cq_whatif(M, P, Baru, WhatIf)),
    mode(Mode, Sementara),
    Hasil = _{mode:Mode, sementara:Sementara, target:P, skill:Skill, gap:Gap,
              kesiapan:Kesiapan, rekomendasi:Rekomendasi, perbandingan:Perbandingan, what_if:WhatIf}.

hasil_alasan(P, K, Hasil, M) :-
    cq6(M, P, K, Rincian),
    mode(Mode, Sementara),
    Hasil = Rincian.put(_{mode:Mode, sementara:Sementara, target:P}).
