/** <module> The server's own spending limit on language models

    The server's keys (fly.io secrets set by eventScale.sh from
    normal-keys.env or event-keys.env) pay for the visitors' assistant
    requests. The environment variable

        LE_SERVER_LLM_BUDGET_USD=10

    is the most, in US dollars, that THIS server may spend with the
    server's keys. Without the variable, or with 0 or an empty value, there
    is no limit and nothing is counted.

    When the tally starts. By default, when the process starts: setting a
    secret restarts the machine, so the tally starts at eventScale.sh's
    "up" or "down". Two variables make the tally last longer:
      - LE_SERVER_LLM_BUDGET_FILE: a file where the tally is kept after each
        call and read again when the process starts. Without it, the file
        llm_budget.txt of LE_MCP_STATE_DIR (the folder where le_throttle.pl
        keeps the totals of the event keys), when that is set. On fly.io the
        disk of a machine is reset when the machine stops and starts again
        (auto-stop), so the file must be on a fly.io volume (docs/dev/scaling.md);
      - LE_SERVER_LLM_BUDGET_SINCE: any text that names the period, such as
        the time of eventScale.sh's "up". A file kept for another period is
        not read: the tally starts again from zero. eventScale.sh sets it at
        each "up" and "down".

    What is counted: every call that goes out with one of the server's own
    keys (llm_client:llm_request/4, whether the caller passed the server's key
    explicitly or let the client find it), at the price of the model:
      - the tokens the provider reports, at llm_prices.pl's per-token price
        when that module is loaded, else at the small table below, else at a
        dear default price (an estimate must never flatter);
      - when the provider reports no tokens, the characters sent and received,
        four characters to a token.
    A call with the visitor's own key costs the server nothing and is not
    counted. The visitor never sees the amounts; the server's log has them.

    The limit is approximate, on purpose and in three ways:
      - calls already in flight when the total reaches the limit still
        finish, so the total can go a little past it;
      - without LE_SERVER_LLM_BUDGET_FILE on a volume, a restart (a deploy,
        a crash, an idle machine that stops) starts a new tally from zero;
      - each machine keeps its own tally: N machines can spend N times the
        limit (docs/dev/scaling.md).

    The same file, with the module renamed lps_llm_budget, is in LPS2
    (src/edges/lps_llm_budget.pl). Kept in sync by hand.
*/

:- module(llm_budget, [
    llm_budget_limit/1,         % -USD                          semidet
    llm_budget_check/0,         % throws llm_budget_spent when spent
    llm_budget_spent/0,         % semidet: the limit is reached
    llm_budget_charge/5,        % +Model, +Provider, +APIModel, +Response, +Texts
    llm_budget_add/1,           % +USD
    llm_budget_estimate/6,      % +Model, +Provider, +APIModel, +InTokens, +OutTokens, -USD
    llm_budget_status/1,        % -Dict
    llm_budget_state/1          % -State: none, available or spent
]).

:- use_module(library(lists)).
:- use_module(library(apply)).

:- dynamic spent_usd/1.         % total so far
:- dynamic spent_calls/1.
:- dynamic tally_loaded/0.      % LE_SERVER_LLM_BUDGET_FILE has been read
spent_usd(0.0).
spent_calls(0).

% ─── The tally on disk (LE_SERVER_LLM_BUDGET_FILE) ───────────────────

tally_file(File) :-
    (   getenv('LE_SERVER_LLM_BUDGET_FILE', F), F \== ''
    ->  File = F
    ;   getenv('LE_MCP_STATE_DIR', Dir), Dir \== '',     % le_throttle.pl's
        exists_directory(Dir),
        directory_file_path(Dir, 'llm_budget.txt', File)
    ).

tally_since(Since) :-
    (   getenv('LE_SERVER_LLM_BUDGET_SINCE', S0) -> atom_string(S0, Since)
    ;   Since = ""
    ).

%   Reads the file once, before the first use of the tally. A file of
%   another period (LE_SERVER_LLM_BUDGET_SINCE) is ignored.
ensure_tally :-
    (   tally_loaded
    ->  true
    ;   with_mutex(llm_budget_file,
            (   tally_loaded -> true
            ;   catch(load_tally, E,
                      print_message(warning, format("LLM budget file: ~w", [E]))),
                assertz(tally_loaded)
            ))
    ).

load_tally :-
    (   tally_file(File), exists_file(File),
        setup_call_cleanup(open(File, read, In), read_term(In, T, []), close(In)),
        T = tally(Since, Spent, Calls),
        tally_since(Since),
        number(Spent), integer(Calls)
    ->  retractall(spent_usd(_)), assertz(spent_usd(Spent)),
        retractall(spent_calls(_)), assertz(spent_calls(Calls))
    ;   true
    ).

%   Written to a new file and renamed, so that a crash in the middle leaves
%   the last tally whole.
save_tally(Spent, Calls) :-
    (   tally_file(File)
    ->  tally_since(Since),
        atom_concat(File, '.new', Tmp),
        catch(( file_directory_name(File, Dir),
                ( exists_directory(Dir) -> true ; make_directory_path(Dir) ),
                setup_call_cleanup(open(Tmp, write, Out),
                                   format(Out, "~q.~n", [tally(Since, Spent, Calls)]),
                                   close(Out)),
                rename_file(Tmp, File) ),
              E, print_message(warning, format("LLM budget file: ~w", [E])))
    ;   true
    ).

%!  llm_budget_limit(-USD) is semidet.
%   The limit of LE_SERVER_LLM_BUDGET_USD; fails when there is none.
llm_budget_limit(USD) :-
    getenv('LE_SERVER_LLM_BUDGET_USD', V),
    V \== '', V \== "",
    catch(atom_number(V, N), _, fail),
    number(N), N > 0,
    USD is float(N).

%!  llm_budget_spent is semidet.
%   True when there is a limit and the tally has reached it.
llm_budget_spent :-
    llm_budget_limit(Limit),
    ensure_tally,
    spent_usd(S),
    S >= Limit.

%!  llm_budget_check is det.
%   Throws error(llm_budget_spent, context(llm_budget, Message)) when
%   the limit is reached; otherwise does nothing.
llm_budget_check :-
    (   llm_budget_spent
    ->  %   The amount stays on the server: the visitor reads only that
        %   the money is spent (the log has the figures, llm_budget_add/1).
        Msg = 'This server has used all the money it may spend on language models for now. To continue, enter your own key for the model\'s provider in the assistant\'s settings.',
        throw(error(llm_budget_spent, context(llm_budget, Msg)))
    ;   true
    ).

%!  llm_budget_charge(+Model, +Provider, +APIModel, +Response, +Texts) is det.
%
%   Adds the cost of one call made with the server's key. Response is the
%   provider's JSON reply (a dict); Texts is a list of the strings sent and
%   received, used only when the reply has no token counts. Does nothing when
%   there is no limit.
llm_budget_charge(Model, Provider, APIModel, Response, Texts) :-
    (   llm_budget_limit(_)
    ->  (   catch(response_tokens(Response, In, Out), _, fail)
        ->  true
        ;   texts_tokens(Texts, In, Out)
        ),
        llm_budget_estimate(Model, Provider, APIModel, In, Out, USD),
        llm_budget_add(USD)
    ;   true
    ).

%!  llm_budget_add(+USD) is det.
%   Adds USD to the tally (also for costs estimated elsewhere, such as an
%   assistant that runs in a sub-process). Writes a line to the log.
llm_budget_add(USD) :-
    (   llm_budget_limit(Limit)
    ->  ensure_tally,
        with_mutex(llm_budget,
            (   retract(spent_usd(S0)), S is S0 + USD, assertz(spent_usd(S)),
                retract(spent_calls(C0)), C is C0 + 1, assertz(spent_calls(C)),
                save_tally(S, C)
            )),
        format(user_error, "LLM budget: ~6f USD spent of ~2f (~d calls)~n", [S, Limit, C])
    ;   true
    ).

%!  llm_budget_estimate(+Model, +Provider, +APIModel, +In, +Out, -USD) is det.
llm_budget_estimate(Model, Provider, APIModel, In, Out, USD) :-
    model_price(Model, Provider, APIModel, PIn, POut),
    USD is In * PIn + Out * POut.

%!  llm_budget_state(-State) is det.
%   What the settings dialog may tell a visitor, without an amount: `none`
%   (no budget), `available` or `spent`.
llm_budget_state(State) :-
    (   \+ llm_budget_limit(_) -> State = none
    ;   llm_budget_spent -> State = spent
    ;   State = available
    ).

%!  llm_budget_status(-Dict) is det.
llm_budget_status(Status) :-
    ensure_tally,
    spent_usd(S), spent_calls(C),
    (   llm_budget_limit(L)
    ->  Status = _{limit: L, spent: S, calls: C}
    ;   Status = _{limit: null, spent: S, calls: C}
    ).

% ─── Tokens ──────────────────────────────────────────────────────────

%   Input tokens include the cached ones, charged at the full price: an
%   estimate must never flatter. Output tokens include the reasoning ones.
response_tokens(R, In, Out) :-
    is_dict(R),
    get_dict(usage, R, U), is_dict(U),
    (   get_dict(prompt_tokens, U, In0)                    % OpenAI-compatible
    ->  In = In0,
        get_dict(completion_tokens, U, Out)
    ;   get_dict(input_tokens, U, In1),                    % Anthropic
        get_dict(output_tokens, U, Out),
        ( get_dict(cache_read_input_tokens, U, CR), number(CR) -> true ; CR = 0 ),
        ( get_dict(cache_creation_input_tokens, U, CW), number(CW) -> true ; CW = 0 ),
        In is In1 + CR + CW
    ),
    number(In), number(Out).

%   No token counts: four characters to a token. The last text is the reply.
texts_tokens(Texts, In, Out) :-
    (   append(Sent, [Reply], Texts)
    ->  true
    ;   Sent = [], Reply = ""
    ),
    foldl(add_length, Sent, 0, InChars),
    add_length(Reply, 0, OutChars),
    In is ceiling(InChars / 4),
    Out is ceiling(OutChars / 4).

add_length(T, N0, N) :-
    (   catch(string_length(T, L), _, fail) -> N is N0 + L
    ;   term_string(T, S), string_length(S, L), N is N0 + L
    ).

% ─── Prices (US dollars per token) ───────────────────────────────────

model_price(Model, Provider, APIModel, In, Out) :-
    (   current_predicate(llm_prices:llm_price/3),
        catch(llm_prices:llm_price(Model, In0, Out0), _, fail)
    ->  In = In0, Out = Out0
    ;   atom_string(APIModel, A0), string_lower(A0, A),
        known_price(Provider, Prefix, In0, Out0),
        sub_string(A, 0, _, _, Prefix)
    ->  In = In0, Out = Out0
    ;   dear_price(In, Out)
    ).

%   A few models, for a server without llm_prices.pl (LPS2) or before its
%   table has loaded; the first prefix that matches wins. December 2026,
%   from LiteLLM's list.
known_price(anthropic, "claude-haiku-5",  1.0e-7, 5.0e-7).
known_price(anthropic, "claude-haiku-4",  1.0e-6, 5.0e-6).
known_price(anthropic, "claude-sonnet",   2.0e-6, 1.0e-5).
known_price(anthropic, "claude-opus-5-5", 4.0e-6, 2.0e-5).
known_price(anthropic, "claude-opus",     5.0e-6, 2.5e-5).
known_price(openai,    "gpt-6-luna",      1.0e-7, 5.0e-7).

%   Anything else: as dear as the dearest model above.
dear_price(5.0e-6, 2.5e-5).
