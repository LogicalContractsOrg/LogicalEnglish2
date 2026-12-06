% The server's spending limit on language models (llm/llm_budget.pl):
% LE_SERVER_LLM_BUDGET_USD, the tally of the calls made with the server's
% keys, and the refusal once the tally reaches the limit.

:- use_module(library(plunit)).
:- use_module('../llm/llm_budget').
:- use_module('../llm/llm_client').

:- begin_tests(llm_budget).

reset :-
    retractall(llm_budget:spent_usd(_)), assertz(llm_budget:spent_usd(0.0)),
    retractall(llm_budget:spent_calls(_)), assertz(llm_budget:spent_calls(0)),
    retractall(llm_budget:tally_loaded).

done :-
    unsetenv('LE_SERVER_LLM_BUDGET_USD'),
    unsetenv('LE_SERVER_LLM_MODELS'),
    unsetenv('LE_SERVER_LLM_BUDGET_FILE'),
    unsetenv('LE_SERVER_LLM_BUDGET_SINCE'),
    unsetenv('LE_MCP_STATE_DIR'),
    reset.

% A restart (here: the tally forgotten) reads the file again; a file of
% another period is ignored.
test(tally_file_survives_restart, [setup(done), cleanup(done)]) :-
    tmp_file(budget, F),
    setenv('LE_SERVER_LLM_BUDGET_FILE', F),
    setenv('LE_SERVER_LLM_BUDGET_SINCE', '2026-12-06T10:00:00Z'),
    setenv('LE_SERVER_LLM_BUDGET_USD', '1'),
    llm_budget_add(0.7),
    reset,                                  % the process starts again
    llm_budget_status(S1),
    abs(S1.spent - 0.7) < 1.0e-9,
    llm_budget_add(0.4),
    llm_budget_spent,
    reset,
    setenv('LE_SERVER_LLM_BUDGET_SINCE', '2026-12-07T09:00:00Z'),
    llm_budget_status(S2),
    S2.spent =:= 0,
    \+ llm_budget_spent,
    delete_file(F).

test(no_limit_counts_nothing, [setup(done), cleanup(done)]) :-
    \+ llm_budget_limit(_),
    llm_budget_charge('claude-haiku-5-5', anthropic, 'claude-haiku-5-5',
                      _{usage: _{input_tokens: 1000000, output_tokens: 0}}, []),
    llm_budget_status(S),
    S.spent =:= 0,
    \+ llm_budget_spent,
    llm_budget_check.

test(zero_or_empty_is_no_limit, [setup(done), cleanup(done)]) :-
    setenv('LE_SERVER_LLM_BUDGET_USD', '0'),
    \+ llm_budget_limit(_),
    setenv('LE_SERVER_LLM_BUDGET_USD', ''),
    \+ llm_budget_limit(_).

test(anthropic_tokens, [setup(done), cleanup(done)]) :-
    setenv('LE_SERVER_LLM_BUDGET_USD', '1'),
    llm_budget_limit(1.0),
    % Haiku 5.5: 0.10 USD a million input tokens, 0.50 a million output.
    llm_budget_charge('claude-haiku-5-5', anthropic, 'claude-haiku-5-5',
                      _{usage: _{input_tokens: 900000, cache_read_input_tokens: 100000,
                                 output_tokens: 200000}}, []),
    llm_budget_status(S),
    abs(S.spent - 0.2) < 1.0e-6,
    S.calls =:= 1,
    \+ llm_budget_spent.

test(openai_tokens, [setup(done), cleanup(done)]) :-
    setenv('LE_SERVER_LLM_BUDGET_USD', '1'),
    llm_budget_estimate('gpt-6-luna', openai, 'gpt-6-luna', 1000000, 1000000, USD),
    USD > 0.

test(no_usage_counts_characters, [setup(done), cleanup(done)]) :-
    setenv('LE_SERVER_LLM_BUDGET_USD', '1'),
    llm_budget_charge('mystery-model', unknown, 'mystery-model', _{}, ["abcdefgh", "abcd"]),
    llm_budget_status(S),
    % 2 tokens in, 1 out, at the dear default price
    abs(S.spent - (2*5.0e-6 + 1*2.5e-5)) < 1.0e-12.

test(spent_refuses_server_key, [setup(done), cleanup((done, unsetenv('ANTHROPIC_API_KEY')))]) :-
    setenv('ANTHROPIC_API_KEY', 'sk-ant-test-server'),
    setenv('LE_SERVER_LLM_BUDGET_USD', '0.01'),
    llm_budget_add(0.02),
    llm_budget_spent,
    catch(llm_client:llm_request('claude-haiku-5-5', "hello", _), E, true),
    E = error(llm_budget_spent, _),
    % the server's key passed explicitly is still the server's
    catch(llm_client:llm_request('claude-haiku-5-5', [role(user, "hello")], _,
                      [api_key('sk-ant-test-server')]), E2, true),
    E2 = error(llm_budget_spent, _).

test(server_key_passed_explicitly_obeys_model_list,
     [setup(done), cleanup((done, unsetenv('ANTHROPIC_API_KEY')))]) :-
    setenv('ANTHROPIC_API_KEY', 'sk-ant-test-server'),
    setenv('LE_SERVER_LLM_MODELS', 'claude-haiku-5-5'),
    catch(llm_client:llm_request('claude-opus-5-5', [role(user, "hello")], _,
                      [api_key('sk-ant-test-server')]), E, true),
    E = error(llm_model_not_allowed(_), _).

test(haiku_in_the_model_list) :-
    llm_client:llm_model('claude-haiku-5-5', anthropic, 'claude-haiku-5-5').

:- end_tests(llm_budget).
