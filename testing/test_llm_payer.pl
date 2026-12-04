% Who pays for an assistant's language model (le_api:llm_payer/3): the user,
% when the browser brings a key for the provider of every model the request
% uses, and then nothing is limited; the server otherwise, and then the
% request spends from the client's budget (classic_web_api.pl, le_throttle.pl).

:- use_module(library(plunit)).
:- use_module('../le_api').

:- begin_tests(llm_payer).

test(assistant_with_users_key) :-
    llm_payer(_{operation: "assistant_command", model: "gpt-4o",
                api_keys: _{openai: "sk-user", anthropic: null}}, 10, user).

test(assistant_with_servers_key) :-
    llm_payer(_{operation: "assistant_command", model: "gpt-4o",
                api_keys: _{openai: "", groq: "gsk-user"}}, 10, server).

test(nl_to_le_default_model_is_groq) :-
    llm_payer(_{operation: "nl_to_le", api_keys: _{groq: "gsk-user"}}, 3, user),
    llm_payer(_{operation: "nl_to_le", api_keys: _{openai: "sk-user"}}, 3, server).

test(contract_needs_a_key_for_every_model) :-
    llm_payer(_{operation: "contract_start", model: "gpt-4o", judge_model: "openai/gpt-oss-120b",
                api_keys: _{openai: "sk-user"}}, 50, server),
    llm_payer(_{operation: "contract_start", model: "gpt-4o", judge_model: "openai/gpt-oss-120b",
                api_keys: _{openai: "sk-user", groq: "gsk-user"}}, 50, user).

test(no_keys_at_all) :-
    llm_payer(_{operation: "assistant_command", model: "gpt-4o"}, _, server).

test(other_operations_call_no_model, [fail]) :-
    llm_payer(_{operation: "answeringQuery"}, _, _).

test(cost_from_environment, [cleanup(unsetenv('LE_ASSISTANT_COST'))]) :-
    setenv('LE_ASSISTANT_COST', 25),
    llm_payer(_{operation: "assistant_command", model: "gpt-4o"}, 25, server).

:- end_tests(llm_payer).

% LE_SERVER_LLM_MODELS limits the models that the server's own keys serve
% (llm_client:server_key_allows/1); a key of the user's own is not limited.
:- begin_tests(server_llm_models, [cleanup(unsetenv('LE_SERVER_LLM_MODELS'))]).

test(no_list_serves_every_model, [setup(unsetenv('LE_SERVER_LLM_MODELS'))]) :-
    llm_client:server_key_allows('gpt-6-luna'),
    llm_client:server_key_allows('claude-sonnet-5'),
    \+ llm_model_not_served(_{operation: "assistant_command", model: "claude-sonnet-5"}, _).

test(listed_models_only, [cleanup(unsetenv('LE_SERVER_LLM_MODELS'))]) :-
    setenv('LE_SERVER_LLM_MODELS', ' gpt-6-luna , groq/* '),
    llm_client:server_key_allows('gpt-6-luna'),
    llm_client:server_key_allows("gpt-6-luna"),
    llm_client:server_key_allows('openai/gpt-oss-120b'),     % a Groq model, by its short name
    \+ llm_client:server_key_allows('gpt-6-sol'),
    \+ llm_client:server_key_allows('claude-sonnet-5').

test(provider_and_model, [cleanup(unsetenv('LE_SERVER_LLM_MODELS'))]) :-
    setenv('LE_SERVER_LLM_MODELS', 'openai/gpt-6-luna,anthropic'),
    llm_client:server_key_allows('gpt-6-luna'),
    llm_client:server_key_allows('claude-opus-5-5'),
    \+ llm_client:server_key_allows('gpt-6.1-sol').

test(not_served_unless_the_user_has_a_key, [cleanup(unsetenv('LE_SERVER_LLM_MODELS'))]) :-
    setenv('LE_SERVER_LLM_MODELS', 'gpt-6-luna'),
    llm_model_not_served(_{operation: "assistant_command", model: "gpt-6-sol"}, M),
    M == "gpt-6-sol",
    \+ llm_model_not_served(_{operation: "assistant_command", model: "gpt-6-luna"}, _),
    \+ llm_model_not_served(_{operation: "assistant_command", model: "gpt-6-sol",
                               api_keys: _{openai: "sk-user"}}, _),
    %  Write it in English's default model is Groq's
    llm_model_not_served(_{operation: "nl_to_le"}, _),
    \+ llm_model_not_served(_{operation: "answeringQuery"}, _).

test(request_refused_before_any_call, [cleanup(unsetenv('LE_SERVER_LLM_MODELS')),
                                       error(llm_model_not_allowed(_), _)]) :-
    setenv('LE_SERVER_LLM_MODELS', 'gpt-6-luna'),
    llm_client:llm_request('gpt-6-sol', "hello", _, []).

:- end_tests(server_llm_models).
