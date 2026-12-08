# Logical English in your coding assistant

*Kind: guide · Audience: users, developers · Status: current (checked 2026-12-08)*

A coding assistant is a program such as Claude Code, Cursor, Codex or Gemini CLI,
in which a large language model (LLM) reads and writes the files of a project for
you. You can add Logical English (LE) to such an assistant with one line. The
assistant can then write rules in Logical English, check them, and answer questions
with them instead of calculating the answers itself.

Each answer then comes from the rules, with an explanation that gives the rules and
facts that the answer uses. The model writes the rules and reports the answers, but
it does not decide them.

## Contents

- [What is installed](#what-is-installed)
- [Installing](#installing)
  - [Claude Code: the plugin](#claude-code-the-plugin)
  - [Any assistant: the skill](#any-assistant-the-skill)
  - [Any assistant: the server alone](#any-assistant-the-server-alone)
- [What to ask](#what-to-ask)
- [Your own server](#your-own-server)

## What is installed

You can install two parts, separately or together.

- **The skill** is a set of instructions for the assistant: what Logical English
  is, when to use it, how to write and check a program, and which mistakes to avoid.
  A skill is a folder with a file named `SKILL.md`, which the assistant reads when a
  request needs it. The skill also has a short script, `le.sh`, that sends questions
  to the Logical English server through the web with the programs `curl` and
  `python3`, so the skill works even when the assistant has no other way to connect
  to the server.
- **The server** is the public Logical English server,
  `https://le2.logicalcontracts.com`. The assistant connects to it through the Model
  Context Protocol (MCP), a standard way for an assistant to use the tools of
  another program. The server offers six tools: they list the example programs, read
  one example program, check a program (`verify`), ask a program a question
  (`query`), search this documentation, and read the facts of a text for a program
  that names a facts background (`read_facts`). See
  [Logical English over MCP](../api/mcp.md) for a description of the tools.

You need no account to use the public server, and it does not keep the programs that
you send to it. But each program travels over the internet to the server, so do not
send it rules or facts that must stay private. For those, run
[your own server](#your-own-server).

## Installing

### Claude Code: the plugin

A plugin is a package for Claude Code that contains a skill and the settings of a
server together. In Claude Code, type:

```
/plugin marketplace add LogicalContractsOrg/LogicalEnglish2
/plugin install logical-english@logical-english
```

The first line gives Claude Code the location of the plugin (this repository on
GitHub), and the second line installs it, with both the skill and the server.

### Any assistant: the skill

In a terminal, in the folder of your project, type:

```
npx skills add LogicalContractsOrg/LogicalEnglish2
```

The `skills` installer asks for which assistants to install the skill, then copies
it into the folder where each assistant reads skills. The installer
knows Claude Code, Cursor, Codex, Gemini CLI, GitHub Copilot, opencode and many
other assistants. Add `-g` to install the skill for all projects of your user
account.

### Any assistant: the server alone

Without the skill, the assistant still sees the server's six tools and their
descriptions. One line adds the server:

| Assistant | Type in a terminal |
|---|---|
| Claude Code | `claude mcp add --transport http logical-english https://le2.logicalcontracts.com/mcp` |
| Codex | `codex mcp add logical-english --url https://le2.logicalcontracts.com/mcp` |
| Gemini CLI | `gemini mcp add --transport http logical-english https://le2.logicalcontracts.com/mcp` |
| Visual Studio Code | `code --add-mcp '{"name":"logical-english","type":"http","url":"https://le2.logicalcontracts.com/mcp"}'` |

To add the server in Cursor:

1. Open **Settings ▸ MCP ▸ Add new MCP server**.
2. Type the address `https://le2.logicalcontracts.com/mcp`.

To add the server in Claude Desktop:

1. Open **Settings ▸ Connectors ▸ Add custom connector**.
2. Type the same address.

## What to ask

Ask in your own words. The skill asks the assistant to write the rules in Logical
English, check them and run them. Three examples:

- *"A household gets the heating grant if it lives in the town and its income
  is under 18000. Households with a member over 75 get it whatever their
  income. Write this as rules, save them to heating.le, and tell me whether
  the Smith household gets it."*
- *"Which cases of these rules do my examples not test?"* The assistant runs a case
  search (`which cases make it the case that …`, see the
  [language reference](../reference/language.md#1711-case-searches-every-case-and-properties)
  §17.11). It lists each case that no scenario tests, each with a scenario that
  tests it.
- *"Can anyone be both eligible and excluded?"* The assistant asks
  `is there a case in which …`. The answer is either such a case, with a scenario
  that shows it, or a statement that there is no such case.

When the assistant saves a program as a `.le` file, you can open the file in the
editor at https://le2.logicalcontracts.com (File ▸ Open). In the editor, you can
run the program, read its explanations and change the program yourself.

## Your own server

The skill and the plugin use the public server unless you point them to another one.
To start a server of your own, see
[the web API](../api/web-api.md#starting-the-server). To use it:

1. For the script of the skill, set the variable `LE_SERVER`, as in
   `export LE_SERVER=http://localhost:3050`.
2. For the tools of the server, add the server with your own address, as in
   `claude mcp add --transport http logical-english http://localhost:3050/mcp`.
