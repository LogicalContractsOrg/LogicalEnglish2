/** <module> The RegelRecht corpus that the translator is built and checked against

    NederlandseDigitaleDienst/regelrecht (formerly MinBZK/regelrecht, EUPL-1.2)
    at corpus_commit/1, fetched by fetch_sources.sh into .cache/regelrecht
    (gitignored). The engine (`packages/engine`, Rust) is built from the same
    commit by fetch_oracle.sh; its `evaluate` binary is the oracle (rr_oracle.pl).
*/
:- module(regelrecht_corpus, [corpus_commit/1, corpus_dir/1, law_dirs/1]).

corpus_commit('9a4d7c79c5e7ed0adf8b7ff12b1887a2913ec41d').   % main, 8 December 2026; schema latest v0.8.26

corpus_dir(Dir) :-
    module_property(regelrecht_corpus, file(F)),
    file_directory_name(F, Here),
    atomic_list_concat([Here, '/.cache/regelrecht'], Dir).

%!  law_dirs(-Dirs) is det.
%   The folders whose law files the census and the twins read: the
%   executable corpus and the demo laws.
law_dirs(['corpus/regulation/nl', 'corpus/demo/regulation/nl']).
