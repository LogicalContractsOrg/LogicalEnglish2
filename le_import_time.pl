:- module(le_import_time, [
    import_time_estimate/3,     % +Importer, +Bytes, -Seconds
    import_time_rate/3,         % +Importer, -FixedSeconds, -SecondsPerKB
    import_time_record/3        % +Importer, +Bytes, +Seconds
]).

/** <module> How long a translation into Logical English takes

File ▸ Open of another system's file (le_import.pl) takes half a second for
most files, and minutes for a few: a large spreadsheet, a Rune file that
DRR's engine checks. The editor warns before a translation that it expects
to take more than a few seconds, and offers to cancel it (editor/src/
client.ts, importForeignFile).

The estimate of a translator is a fixed time and a time for each kilobyte
of the upload: default_rate/3, measured on a developer's machine on 4 December
2026, after the speed-ups of that day (testing/migration_smoke, and the
originals of the JURIX tutorial: a 166 KB Excel workbook in 78 s, a 34 KB
Rune file of DRR with a report in 55 s). Each translation that this server finishes
is recorded: the ratio of its time to the estimate calibrates the estimates
of that translator on this server (a hosted server is slower or faster than
the machine of the table). Only the last few ratios count, and nothing is
kept on disk.
*/

:- use_module(library(lists)).

:- dynamic observed/2.          % Importer, Ratio (newest first)

%   default_rate(Importer, FixedSeconds, SecondsPerKB)
default_rate(miniscript,  2.0,  0.10).
default_rate(oia,         0.5,  0.05).
default_rate(socotra,     1.0,  0.02).
default_rate(solidity,    1.5,  0.10).
default_rate(scasp,       1.0,  0.10).
default_rate(blawx,       1.5,  0.02).
default_rate(drools,      0.5,  0.10).
default_rate(epilog,      0.5,  0.10).
default_rate(legalruleml, 1.0,  0.05).
default_rate(oipa,        0.5,  0.02).
default_rate(daml,        0.5,  0.10).
default_rate(ponens,      0.5,  0.10).
default_rate(l4,          1.5,  0.20).
default_rate(rulespec,    0.5,  0.02).
default_rate(openfisca,   0.5,  0.05).
default_rate(catala,      0.5,  0.05).
default_rate(rune,        9.0,  1.40).
default_rate(ruml,        1.0,  0.10).
default_rate(dmn,         0.5,  0.05).
default_rate(spreadsheet, 1.0,  0.45).
default_rate(lomo,        1.5,  0.10).

fallback_rate(1.0, 0.10).

keep(8).                        % the ratios kept for each translator

%!  import_time_rate(+Importer, -Fixed, -PerKB) is det.
%
%   The rate of Importer on this server: the default, times the median of
%   the recorded ratios.
import_time_rate(Importer0, Fixed, PerKB) :-
    to_atom(Importer0, Importer),
    (   default_rate(Importer, F0, P0) -> true ; fallback_rate(F0, P0) ),
    calibration(Importer, K),
    Fixed is F0 * K,
    PerKB is P0 * K.

%!  import_time_estimate(+Importer, +Bytes, -Seconds) is det.
import_time_estimate(Importer, Bytes, Seconds) :-
    import_time_rate(Importer, F, P),
    Seconds is F + P * Bytes / 1024.

%!  import_time_record(+Importer, +Bytes, +Seconds) is det.
%
%   A translation of Bytes by Importer took Seconds on this server.
import_time_record(Importer0, Bytes, Seconds) :-
    to_atom(Importer0, Importer),
    (   default_rate(Importer, F, P) -> true ; fallback_rate(F, P) ),
    Base is F + P * Bytes / 1024,
    (   Base > 0, number(Seconds), Seconds >= 0
    ->  Ratio is max(0.1, min(10, Seconds / Base)),
        with_mutex(le_import_time,
            (   findall(R, observed(Importer, R), Rs0),
                keep(N), N1 is N - 1,
                ( length(Rs0, L), L > N1 -> length(Rs1, N1), append(Rs1, _, Rs0) ; Rs1 = Rs0 ),
                retractall(observed(Importer, _)),
                forall(member(R, [Ratio|Rs1]), assertz(observed(Importer, R)))
            ))
    ;   true
    ).

calibration(Importer, K) :-
    findall(R, observed(Importer, R), Rs),
    (   Rs == []
    ->  K = 1
    ;   msort(Rs, S), length(S, N), I is N // 2, nth0(I, S, K)
    ).

to_atom(X, A) :- ( atom(X) -> A = X ; atom_string(A, X) ).
