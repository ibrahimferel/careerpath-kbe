:- use_module(server).
:- initialization(main, main).

main(Args) :-
    (   Args = [] -> Mode = contoh, Port = 8080
    ;   Args = [Mode], memberchk(Mode, [contoh, final]) -> Port = 8080
    ;   Args = [Mode, Text], memberchk(Mode, [contoh, final]),
        catch(atom_number(Text, Port), _, fail), integer(Port), between(1, 65535, Port)
    ->  true
    ;   format(user_error, 'Penggunaan: swipl -q -s app/run.pl -- [contoh|final] [port]~n', []),
        halt(2)
    ),
    mulai(Mode, Port),
    format('CareerPath-KBE (~w): http://127.0.0.1:~d/~n', [Mode, Port]),
    flush_output,
    thread_get_message(berhenti).
