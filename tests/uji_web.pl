:- use_module(library(http/http_open)).
:- use_module(library(http/json)).
:- use_module(library(http/thread_httpd), [http_current_server/2]).
:- use_module(library(thread)).
:- use_module('../app/server').

:- begin_tests(web, [setup(mulai(contoh, Port)), cleanup(berhenti(Port))]).

test(katalog_contoh) :-
    get('/api/katalog', 200, Data),
    assertion(Data.mode == "contoh"),
    assertion(Data.sementara == true),
    length(Data.mata_kuliah, 111),
    Data.peran = [Backend, DataML],
    assertion(Backend.id == "backend"),
    assertion(DataML.id == "data_ml").

test(halaman_dan_aset_disajikan) :-
    forall(member(Path-Expected, [ '/'-"Analisis transkrip",
                                  '/style.css'-".workspace",
                                  '/app.js'-"function showReport" ]),
           ( url(Path, URL),
             setup_call_cleanup(http_open(URL, In, [status_code(200)]),
                                read_string(In, _, Konten), close(In)),
             assertion(sub_string(Konten, _, _, _, Expected)) )).

test(m001_konsisten_dengan_r1_sampai_r6) :-
    get('/api/contoh', 200, Profil),
    assertion(Profil.id == "m001"),
    assertion(Profil.semester == 5),
    assertion(Profil.ips =:= 3.14),
    length(Profil.transkrip, 22),
    post('/api/analisis', _{profil:"m001", target:"backend", target_baru:"data_ml"}, 200, Hasil),
    assertion(Hasil.sementara == true),
    item_id("sql", Hasil.skill, SQL),
    assertion(SQL.level == 3),
    assertion(SQL.jejak.aturan == "r1"),
    item_id("pengujian", Hasil.gap, Pengujian),
    assertion(Pengujian.status == "belum_lulus"),
    item_id("arsitektur_api", Hasil.gap, API),
    assertion(API.status == "tidak_diketahui"),
    assertion(Hasil.kesiapan.status == "belum"),
    assertion(Hasil.kesiapan.jumlah_belum_terpenuhi == 3),
    assertion(Hasil.kesiapan.jejak.aturan == "r3"),
    assertion(Hasil.rekomendasi.batas_sks == 22),
    Hasil.rekomendasi.direkomendasikan = [Keamanan],
    assertion(Keamanan.kode == "ef234607"),
    assertion(Keamanan.sks == 3),
    findall(K, (member(MK, Hasil.rekomendasi.ditolak), K = MK.kode), Ditolak),
    assertion(Ditolak == ["er234402", "er234503"]),
    Hasil.perbandingan.peringkat = [DataML, Backend],
    assertion(DataML.id == "data_ml"),
    assertion(DataML.status == "hampir"),
    assertion(DataML.jumlah_belum_terpenuhi == 2),
    assertion(Backend.id == "backend"),
    assertion(Hasil.perbandingan.paling_cocok.id == "data_ml"),
    assertion(Hasil.what_if.selisih == -1).

test(cq6_http, [forall(member(Kode-Alasan, [
        "er234402"-"prasyarat_belum_lulus", "ef234201"-"sudah_lulus",
        "ef234501"-"tidak_menutup_gap_wajib"]))]) :-
    post('/api/alasan', _{profil:"m001", target:"backend", kode:Kode}, 200, Hasil),
    Hasil.alasan = [AlasanData],
    assertion(AlasanData.kode == Alasan),
    assertion(Hasil.jejak.aturan == "r4"),
    assertion(string(Hasil.penjelasan)),
    (   Alasan == "prasyarat_belum_lulus"
    ->  assertion(AlasanData.mata_kuliah == ["er234301"]),
        Premis = Hasil.jejak.premis,
        assertion((member(Fakta, Premis), get_dict(jenis, Fakta, "tidak_ada"),
                   get_dict(isi, Fakta, "lulus(m001,er234301,_)")))
    ;   true
    ).

test(transkrip_contoh_yang_disunting) :-
    get('/api/contoh', 200, Profil),
    post('/api/analisis', _{target:"backend", semester:Profil.semester, ips:Profil.ips,
                           transkrip:[_{kode:"ef234607", nilai:"A"}|Profil.transkrip]}, 200, Hasil),
    assertion(Hasil.kesiapan.status == "hampir"),
    assertion(Hasil.kesiapan.jumlah_belum_terpenuhi == 2),
    get('/api/contoh', 200, Setelah),
    assertion(Profil =@= Setelah).

test(permintaan_paralel_terisolasi) :-
    concurrent(3, [analisis_sql("C", "kurang", 1),
                   analisis_sql("A", "terpenuhi", 3),
                   analisis_sql("E", "belum_lulus", null)], []),
    fakta_sementara_kosong.

test(snapshot_bersih_saat_error) :-
    catch(server:dengan_profil(manual(5, 3, [ef234104-c]),
                               plunit_web:profil_aktif_lalu_error),
          error_uji, Error = tertangkap),
    assertion(Error == tertangkap),
    fakta_sementara_kosong.

test(input_tidak_valid, [forall(member(Patch-Kode, [
        _{target:"tidak_terdaftar"}-"peran_tidak_valid",
        _{target_baru:"tidak_terdaftar"}-"peran_tidak_valid",
        _{semester:0}-"semester_tidak_valid",
        _{semester:"5"}-"semester_tidak_valid",
        _{ips:4.1}-"ips_tidak_valid",
        _{transkrip:[_{kode:"bukan_mk", nilai:"a"}]}-"kode_tidak_valid",
        _{transkrip:[_{kode:"ef234104", nilai:"nilai_asing"}]}-"nilai_tidak_valid",
        _{transkrip:[_{kode:"EF4104", nilai:"a"}, _{kode:"ef234104", nilai:"B"}]}-"kode_duplikat",
        _{profil:"m001"}-"profil_tidak_valid"
    ]))]) :-
    Data = _{target:"backend", semester:5, ips:3.14, transkrip:[]},
    post('/api/analisis', Data.put(Patch), 422, Hasil),
    assertion(Hasil.error.kode == Kode),
    fakta_sementara_kosong.

test(http_metode_salah) :-
    get('/api/analisis', 405, Hasil),
    assertion(Hasil.error.kode == "metode_tidak_diizinkan").

test(http_json_rusak) :-
    baca('/api/analisis', [post(string('application/json', '{"target":'))], 400, Hasil),
    assertion(Hasil.error.kode == "json_tidak_valid").

test(http_menolak_teks_setelah_objek_json) :-
    Body = '{"profil":"m001","target":"backend"} {}',
    baca('/api/analisis', [post(string('application/json', Body))], 400, Hasil),
    assertion(Hasil.error.kode == "json_tidak_valid").

test(http_tipe_konten_salah) :-
    baca('/api/analisis', [post(string('text/plain', '{}'))], 415, Hasil),
    assertion(Hasil.error.kode == "tipe_konten").

test(mode_final_ditolak_di_proses_contoh,
     [throws(error(permission_error(load, mode_kb, final), _))]) :-
    mulai(final, _).

analisis_sql(Nilai, Status, Level) :-
    post('/api/analisis', _{target:"backend", semester:5, ips:3.14,
                           transkrip:[_{kode:"EF4104", nilai:Nilai}]}, 200, Hasil),
    item_id("sql", Hasil.gap, SQL),
    assertion(SQL.status == Status),
    assertion(SQL.level == Level).

profil_aktif_lalu_error(M) :-
    assertion(user:mahasiswa(M, _, _)),
    assertion(user:semester_berjalan(M, 5)),
    assertion(user:ips_terakhir(M, 3)),
    assertion(user:lulus(M, ef234104, c)),
    throw(error_uji).

fakta_sementara_kosong :-
    assertion(\+ (user:mahasiswa(M, _, _), M \== m001)),
    assertion(\+ (user:semester_berjalan(S, _), S \== m001)),
    assertion(\+ (user:ips_terakhir(I, _), I \== m001)),
    assertion(\+ (user:lulus(L, _, _), L \== m001)).

item_id(Id, Items, Item) :-
    member(Item, Items), Item.id == Id, !.

get(Path, Status, Data) :-
    baca(Path, [], Status, Data).

post(Path, Payload, Status, Data) :-
    baca(Path, [post(json(Payload))], Status, Data).

baca(Path, Opsi, Status, Data) :-
    url(Path, URL),
    setup_call_cleanup(http_open(URL, In, [status_code(Kode),
                                           header(cache_control, Cache)|Opsi]),
                       json_read_dict(In, Data), close(In)),
    assertion(Kode == Status),
    assertion(Cache == 'no-store').

url(Path, URL) :-
    once(http_current_server(server:http_dispatch, Port)),
    format(atom(URL), 'http://127.0.0.1:~d~w', [Port, Path]).

:- end_tests(web).
