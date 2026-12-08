# Signing in, and what a licence adds

*Kind: guide · Audience: everyone who uses the hosted editor · Status: current (2026-10-04)*

You do not need an account to use Logical English: almost all the functions in this
documentation work without a sign-in. There are two exceptions. On the hosted
editor, the translators of other systems are available to every signed-in visitor,
and the few functions that the section *The two licences* lists below need a
licence.

## One sign-in for Logical English and LPS

The hosted Logical English editor (`le2.logicalcontracts.com`) and the hosted LPS
editor (`lps2.logicalcontracts.com`) share one sign-in. LPS, short for Logic
Production Systems, is the sister language for programs that act over time. When you
sign in on one site, you are also signed in on the other, and when you sign out on
one site, you are signed out on both.

To sign in, click **Login** at the top right of the start page or of the executive
view, or open the page `/login`.

You can sign in in three ways:

- **Sign in with Google**, with any Google account.
- **Sign in with GitHub**, with any GitHub account.
- **An email address and a password** that Logical Contracts made for you. You
  cannot make such an account yourself: use Google or GitHub instead.

Google and GitHub give us your email address and nothing more. We do not see your
Google or GitHub password.

A sign-in stays valid for 14 days, or until you click **Logout**.

## The translators: a sign-in, and no licence

With the translators of other systems, **File ▸ Open** opens a file of another rules
system (for example Oracle Intelligent Advisor, Socotra, Blawx or Drools), and
**File ▸ Export** writes a program for such a system (see
[Other systems: importing and exporting](../integrations/index.md)).

On the hosted editor the translators are available to every signed-in visitor, with
no licence; if you have not signed in, the editor asks you to. The sign-in is there
so that the hosted editor's usage limits, which apply to the translators too, can be
counted per account.

The translators are open source: anyone can read, use and change their code. They
are part of the Logical English software (the folder `migration/`), so a copy of
Logical English on your own computer has them too. A server with no sign-in gives
them to every visitor.

## The two licences

When you sign in, the site looks up the licences for your email address. Each
licence has an expiry date.

| Licence | What it adds |
|---|---|
| **LE Contract Assistant** | The **LE Contract Assistant**, which writes the first draft of a program from a contract, its schedules and its cases ([the assistants](assistants.md#the-contract-assistant)). The licence also adds the private example programs, including those that the translators wrote from sources that we may not be allowed to publish. Before November 2026 this licence was called *Logical English Translators*, and the translators were part of it. |
| **InsurLE** | The InsurLE language extensions: a *which* in the conclusion of a rule, conditions that start with *unless*, groups of conditions below *either*, *any of* or *all of*, and conditions numbered 1., 2., 3. The licence also adds InsurLE's example programs. |

A person can have either licence, or both. To obtain a licence, contact Logical
Contracts (logicalcontracts.com).

## What you see without a licence

- The translators of other systems work once you have signed in, with no licence.
- The Contract Assistant's page says which licence it is part of, and lets you sign
  in.
- The private examples are not in the list. A link to a private example sends you to
  the sign-in page and, if your account has the licence, back to the example.
- A program can number its conditions (`if:` followed by `1.`, `2.`, ...). Without
  the licence, each such rule shows an error saying that numbered conditions are part
  of the InsurLE licence, and LE reads the rule as never true, so the program never
  gives an incorrect answer because of a construct that LE could not read. If you
  write the same conditions one after the other, with *and* and *or* between them,
  the rule works for every user.
- LE does not recognise the other InsurLE constructs, for example a *which* in a
  conclusion. The editor reports such a sentence as one that it cannot match to a
  template (a sentence pattern declared at the start of the program).

## What the sites keep about you

- In your browser: a cookie (a small file) called `lc_session`, which holds your
  email address and the method that you used to sign in, for 14 days, so that both
  sites can recognise you. While you sign in with Google or GitHub, a second cookie,
  `lc_oauth`, stays for a maximum of ten minutes.
- On the sites: nothing, if you do not have a licence. If you have a licence, the
  licences table holds your email address, the licence, and its expiry date.

The site does not keep the programs that you write with your account.

The [privacy notice](../privacy.md) gives the same information in full: who is
responsible, which other companies use the data, and how to have your data
removed.
