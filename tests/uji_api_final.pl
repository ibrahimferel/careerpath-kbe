:- use_module(library(http/http_open)).
:- use_module(library(http/http_json)).
:- use_module(library(http/thread_httpd), [http_current_server/2]).
:- use_module('../app/server').

:- begin_tests(api_final, [setup(mulai(final, Port)), cleanup(berhenti(Port))]).

test(katalog_dataset) :-
    ambil('/api/katalog', [], 200, Data),
    assertion(Data.mode == "final"),
    length(Data.skill, 29),
    length(Data.peran, 4),
    length(Data.kebutuhan, 31),
    assertion(Data.status_kb.jumlah_skill == 29),
    assertion(integer(Data.status_kb.skill_tanpa_pemetaan)).

test(analisis_semua_peran, [forall(member(P-N, [
        "backend"-6, "data_ml"-5, "network_security"-4, "frontend"-5]))]) :-
    ambil('/api/analisis', [post(json(_{profil:"m001", target:P}))], 200, Data),
    assertion(Data.mode == "final"),
    length(Data.skill, 29),
    length(Data.gap, N),
    assertion(Data.target == P),
    assertion(Data.kesiapan.jejak.aturan == "r3").

test(whatif_dan_cq6) :-
    ambil('/api/analisis', [post(json(_{profil:"m001", target:"backend",
                                       target_baru:"frontend"}))], 200, Data),
    assertion(Data.what_if.asal.id == "backend"),
    assertion(Data.what_if.baru.id == "frontend"),
    ambil('/api/alasan', [post(json(_{profil:"m001", target:"frontend",
                                     kode:"ef234201"}))], 200, Alasan),
    Alasan.alasan = [A],
    assertion(A.kode == "sudah_lulus").

test(profil_manual_dan_validasi) :-
    ambil('/api/analisis', [post(json(_{target:"frontend", semester:5, ips:3.14,
        transkrip:[_{kode:"ef234104", nilai:"a"}]}))], 200, Data),
    assertion(Data.target == "frontend"),
    ambil('/api/analisis', [post(json(_{profil:"m001", target:"asing"}))], 422, Error),
    assertion(Error.error.kode == "peran_tidak_valid"),
    assertion(\+ (user:lulus(M, _, _), M \== m001)).

test(cors_preflight) :-
    url('/api/analisis', URL),
    setup_call_cleanup(
        http_open(URL, In, [method(options), request_header('Origin'='http://localhost:5173'),
            request_header('Access-Control-Request-Method'='POST'),
            request_header('Access-Control-Request-Headers'='content-type'),
            status_code(Status), header(access_control_allow_origin, Origin),
            header(access_control_allow_methods, Methods),
            header(access_control_allow_headers, Headers)]),
        (assertion(Status == 200), assertion(Origin == 'http://localhost:5173'),
         assertion(sub_atom(Methods, _, _, _, 'POST')),
         assertion(sub_atom(Headers, _, _, _, 'Content-Type'))),
        close(In)).

test(cors_pada_error_json) :-
    url('/api/analisis', URL),
    setup_call_cleanup(
        http_open(URL, In, [post(json(_{profil:"m001", target:"asing"})),
            request_header('Origin'='http://localhost:5173'),
            status_code(Status), header(access_control_allow_origin, Origin)]),
        (json_read_dict(In, _), assertion(Status == 422),
         assertion(Origin == 'http://localhost:5173')),
        close(In)).

ambil(Path, Options, Status, Data) :-
    url(Path, URL),
    setup_call_cleanup(http_open(URL, In, [status_code(Code)|Options]),
                       json_read_dict(In, Data), close(In)),
    assertion(Code == Status).

url(Path, URL) :-
    once(http_current_server(server:http_dispatch, Port)),
    format(atom(URL), 'http://127.0.0.1:~d~w', [Port, Path]).

:- end_tests(api_final).
