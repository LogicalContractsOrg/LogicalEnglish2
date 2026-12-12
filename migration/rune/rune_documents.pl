/*  The public addresses of the regulations the Rune twins cite (the
    review of the migrations, R1): a rule's provenance names the regulation
    as DRR's corpus declarations do (rune_twin:document_name/2), and the
    twin says once where each is published:

        "ESMA 648/2012 RTS" is published at "https://eur-lex.europa.eu/...".

    Written by hand, each address checked on 12 December 2026. A document
    whose name starts with a prefix below has its address; the DTCC message
    specifications and versions 3.1 and 3.2 of the CFTC's technical
    specification have no public address that could be checked, and are
    left without one.
*/
:- module(rune_documents, [
    document_items/2        % +Items, -DocumentItems: document/2 items for the documents Items cite
]).

%   address(Prefix, URL): the first prefix that a document's name starts
%   with gives its address.
address('CFTC 17 CFR Parts 45 Version 3.1', none).
address('CFTC 17 CFR Parts 45 Version 3.2', none).
address('CFTC Part 45, DTCC specification', none).
address('CPMI-IOSCO', 'https://www.bis.org/cpmi/publ/d175.htm').
address('CFTC 17 CFR Parts 45 Version 3.0', 'https://www.cftc.gov/media/6576/download').
address('CFTC Part 45', 'https://www.cftc.gov/media/6576/download').
address('CFTC Margin', 'https://www.cftc.gov/media/6576/download').
address('CFTC Valuation', 'https://www.cftc.gov/media/6576/download').
address('ESMA 648/2012 R', 'https://eur-lex.europa.eu/eli/reg_del/2022/1855/oj/eng').
address('ESMA 648/2012 Margin', 'https://eur-lex.europa.eu/eli/reg_del/2022/1855/oj/eng').
address('ESMA 648/2012', 'https://eur-lex.europa.eu/eli/reg/2012/648/oj/eng').
address('FCA PS23/2', 'https://www.fca.org.uk/publications/policy-statements/ps23-2-changes-reporting-requirements-data-quality-registration-trade-repositories-emir').
address('ASIC ', 'https://www.legislation.gov.au/F2022L01706/latest').
address('CSA Trade', 'https://osc.ca/sites/default/files/2024-10/rule_20241010_91-507_trade-repositories-derivatives-data-reporting.pdf').
address('CSA Margin', 'https://osc.ca/sites/default/files/2024-10/rule_20241010_91-507_trade-repositories-derivatives-data-reporting.pdf').
address('CSA Valuation', 'https://osc.ca/sites/default/files/2024-10/rule_20241010_91-507_trade-repositories-derivatives-data-reporting.pdf').
address('SEC Trade', 'https://www.ecfr.gov/current/title-17/chapter-II/part-242/subject-group-ECFR85dbc2a0e9d1443').
address('HKMA ', 'https://www.elegislation.gov.hk/hk/cap571AL').
address('JFSA ', 'https://www.japaneselawtranslation.go.jp/en/laws/view/4459/en').
address('MAS ', 'https://sso.agc.gov.sg/SL/SFA2001-S668-2013').

document_address(Doc, URL) :-
    \+ sub_atom(Doc, _, _, _, 'DTCC'),
    address(P, U), sub_atom(Doc, 0, _, _, P), !,
    U \== none, URL = U.

%   The documents the rules of Items cite (as_stated_in in a rule's
%   provenance), each once, in the order of first citation.
document_items(Items, Docs) :-
    findall(D, ( member(rule(_, _, Os), Items), member(provenance(P), Os),
                 member(as_stated_in(D0), P), atom_string(D, D0) ), Ds0),
    dedup(Ds0, Ds),
    findall(document(D, [url(U)]), ( member(D, Ds), document_address(D, U) ), Docs).

dedup([], []).
dedup([X|Xs], [X|Ys]) :- exclude(==(X), Xs, Rest), dedup(Rest, Ys).
