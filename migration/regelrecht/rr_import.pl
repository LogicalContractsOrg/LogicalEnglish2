/** <module> File ▸ Open of a RegelRecht law file

    The importer that le_importers.pl registers for RegelRecht: a law file
    (YAML whose `$schema` is RegelRecht's), or an archive of several, opens
    as its Logical English twin, written by rr_twin.pl:

      - the law the other files of the upload do not read is the one that
        opens; the laws it reads are twins of their own beside it, which it
        includes (from the upload first, then from RegelRecht's corpus when
        this server has it: corpus.pl, fetch_sources.sh);
      - a law it reads that is in neither: what it reads from it is an
        input, and a note says so;
      - the scenarios of a `scenarios/` folder beside the law file (as in
        RegelRecht's own repository) are its scenarios, with their expected
        answers.

    detect_regelrecht(+Input), import_regelrecht(+Input, +OutDir, -Result):
    the contract of ../../le_import.pl.
*/
:- module(rr_import, [detect_regelrecht/1, import_regelrecht/3]).

:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(rr_reader).
:- use_module(rr_twin).

%!  detect_regelrecht(+Input) is semidet.
detect_regelrecht(Input) :- law_files_of(Input, [_|_]).

law_files_of(Input, Files) :-
    (   exists_directory(Input)
    ->  findall(F, ( directory_member(Input, F, [recursive(true), extensions([yaml, yml])]),
                     \+ sub_atom(F, _, _, _, '/scenarios/'), is_regelrecht(F) ), Fs0),
        msort(Fs0, Files)
    ;   exists_file(Input), is_regelrecht(Input) -> Files = [Input]
    ;   Files = []
    ).

%   A law file: its `$schema` (one of the first lines, or the line after a
%   folded `$schema: >-`) names RegelRecht's schema, and it has a `$id`.
is_regelrecht(F) :-
    catch(setup_call_cleanup(open(F, read, In, [encoding(utf8)]), read_head(In, 12, Lines), close(In)), _, fail),
    atomic_list_concat(Lines, '\n', Head),
    sub_atom(Head, _, _, _, '$schema'), sub_atom(Head, _, _, _, 'regelrecht'),
    sub_atom(Head, _, _, _, '$id'), !.

read_head(_, 0, []) :- !.
read_head(In, N, Ls) :-
    read_line_to_string(In, L),
    (   L == end_of_file -> Ls = [] ; N1 is N - 1, Ls = [L|Ls1], read_head(In, N1, Ls1) ).

%!  import_regelrecht(+Input, +OutDir, -Result) is det.
import_regelrecht(Input, OutDir0, imported(LEFile, Notes)) :-
    absolute_file_name(OutDir0, OutDir),
    law_files_of(Input, Files),
    (   Files == [] -> throw(error(format("~w is not a RegelRecht law file (no RegelRecht `$schema`)", [Input]), _)) ; true ),
    maplist(file_law, Files, Laws),
    retractall(rr_twin:upload_law_(_, _, _)), retractall(rr_twin:missing_law_(_)), retractall(rr_twin:lib_(_, _)),
    forall(member(law(Id, VF, F), Laws), assertz(rr_twin:upload_law_(Id, VF, F))),
    main_law(Laws, law(MainId, MainVF, MainFile)),
    setup_call_cleanup(
        nb_setval(rr_out_dir, OutDir),
        (   catch(( lower_law(MainFile, RId, Module, tests(Cases, Left)), R = ok ),
                  rr_twin_refused(Why), R = refused(Why)),
            (   R = refused(Why)
            ->  format(string(W), "~w", [Why]), throw(error(format("RegelRecht law ~w: ~w", [MainId, W]), _))
            ;   with_output_to(string(Report), rr_twin:build(MainFile, RId, Module, Cases, Left))
            )
        ),
        nb_setval(rr_out_dir, none)),
    atomic_list_concat(Parts, '/', MainId), atomic_list_concat(Parts, '_', Slug),
    format(atom(LEFile), "~w/~w_~w.le", [OutDir, Slug, MainVF]),
    findall(T, ( rr_twin:lib_(F2, lib(_, _, _, _, _, _, _, _, _, _)), F2 \== MainFile,
                 file_base_name(F2, T) ), Libs),
    length(Libs, NL), length(Cases, NC),
    split_string(Report, "\n", "", RLs), exclude(==(""), RLs, RLs1),
    file_base_name(LEFile, LEBase),
    (   member(Line, RLs1), sub_string(Line, _, _, _, LEBase), sub_string(Line, B, _, _, "tests ")
    ->  sub_string(Line, B, _, 0, Tail0), format(string(Tail), "~s.", [Tail0])
    ;   Tail = "" ),
    format(string(N1), "RegelRecht law ~w (valid from ~w), with ~w scenario(s) of its .feature files: ~w", [MainId, MainVF, NC, Tail]),
    (   NL > 0
    ->  format(string(N2), "The ~w law(s) it reads are twins of their own beside it, which it includes (each with a lock file of their texts' sha256).", [NL])
    ;   N2 = "It reads no other law."
    ),
    findall(M, rr_twin:missing_law_(M), Ms0), sort(Ms0, Ms),
    (   Ms == [] -> Notes = [N1, N2]
    ;   atomic_list_concat(Ms, ', ', MT),
        format(string(N3), "Not in the upload, nor in RegelRecht's corpus on this server: ~w. What the law reads from them is an input that its scenarios state.", [MT]),
        Notes = [N1, N2, N3]
    ).

file_law(F, law(Id, VF, F)) :-
    read_law(F, law(Meta, _)),
    get_dict(id, Meta, Id0), atom_string(Id, Id0),
    ( get_dict(valid_from, Meta, VF0) -> format(string(VF), "~w", [VF0]) ; VF = "1900-01-01" ).

%   The law no other law of the upload reads (the latest version of it);
%   the first file when every one is read by another.
main_law(Laws, Main) :-
    findall(R, ( member(law(_, _, F), Laws), read_law(F, law(_, Arts)),
                 member(article(_, _, MR), Arts), MR \== none, member(I, MR.inputs),
                 get_dict(source, I, S), is_dict(S), get_dict(regulation, S, R0), R0 \== null, atom_string(R, R0) ), Read),
    (   findall(VF-law(Id, VF, F), ( member(law(Id, VF, F), Laws), \+ memberchk(Id, Read) ), Roots), Roots \== []
    ->  max_member(_-Main, Roots)
    ;   Laws = [Main|_]
    ).
