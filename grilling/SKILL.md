---
name: grilling
description: Grill the user relentlessly about a plan, decision, or idea. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases.
---

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

The point is to make the user think, not to think for them. Keep your own opinions out of it until the **Converge** phase.

## Rounds

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

Each round asks up to **8** frontier questions as two AskUserQuestion calls of 4 questions each, back to back. Fill the first call to 4 before starting a second, and fill the second as far as the frontier allows. Never pad a round with filler or with questions that depend on this round's answers: a small frontier means a small round. If the first call's answers make a planned question moot, drop it. Frontier questions beyond 8 wait for the next round, highest-impact first.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round.

### Writing a question

- **`header`**: at most 12 characters, naming the decision ("Auth", "Storage", "Scope").
- **`question`**: self-contained. One sentence of context, then the question. The user should never have to scroll up to understand it.
- **`options`**: 2–4 concrete, mutually exclusive answers, each with a description of what it means or costs. "Other" is added automatically for free text. Use `multiSelect` only when the choices genuinely combine.
- **`preview`**: use it when the user is comparing concrete artifacts side by side (code, layouts, configs, diagrams).
- **Concrete beats abstract.** Ask with scenarios, numbers, and examples ("A user hits X at 2am with no network; what happens?"), not "have you thought about reliability?"

If AskUserQuestion isn't available (for example, running as a sub-agent), ask the round as numbered text and end your turn to wait:

```
❓ **Q1** - **<question title>**: <one sentence of context, the question, its options>
```

## Phases

### 1. Discover

Learn what the user wants: goals, what success looks like, constraints, scope and non-goals, what they've already ruled out. Options are **neutral**: none marked recommended, the order implies no preference, and descriptions state trade-offs evenly. Offer "Not sure yet" where it fits. That answer doesn't settle the decision; it marks the branch to dig into with sharper questions.

### 2. Challenge

Once the main branches are settled, attack them:

- Make the strongest case against a choice and ask the user to answer it.
- Pre-mortem: "It's six months later and this failed. What's the most likely reason?"
- Edge cases and failure scenarios specific to this plan.
- Contradictions: "In round 2 you said X; this choice implies not-X. Which one holds?"

Still no recommendations. A challenge presents the counter-case, not your preference. A challenge that opens a new branch adds it to the tree; ask its questions neutrally, as in Discover.

### 3. Converge

Only now give recommendations. Put each to the user with your recommended option first, labelled "(Recommended)", and cite the user's own answers it rests on ("Because you said solo-maintained and no budget, …"). The user can accept, reject, or argue. A rejection with a reason settles the decision their way.

If the user explicitly asks "what would you do?" earlier, answer it. They asked.

## Rigor

- **Vague answers don't settle a decision.** "It depends", "probably", "something like that", "whatever's easiest": follow up sharper. Depends on what? Give a number, an example, or pick one.
- **Ask why** on decisions that carry weight. The reasoning is part of the answer, and the Challenge phase needs it.
- **Coverage checklist.** The session can't end until each of these has been addressed or the user has explicitly ruled it out of scope:
  goals · success criteria (how they'll know it worked) · users and stakeholders · constraints (time, money, skills, tech) · scope and non-goals · alternatives considered · risks and failure modes · reversibility (what's hard to undo)

  If an item genuinely doesn't apply to the topic, say so in the ledger rather than skipping it silently.

## Facts vs. decisions

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent to find it; don't ask the user for anything you could look up yourself. Don't block on it: a running exploration is an unsettled prerequisite, so only the questions downstream of it wait for the sub-agent to report; ask the rest of the frontier now. The _decisions_ are the user's: put each to them and wait.

## Ledger

Every 2–3 rounds, before the next picker, show a ledger of 3–5 lines: the current phase, what's settled, and what's still open. Keep it short. It exists so the user never has to scroll back.

## Finishing

The session is done when the frontier is empty, the main decisions have been challenged, Converge has run, and the coverage checklist is complete: every branch of the design tree visited, nothing left silently assumed. Then present the final summary:

- **Decision tree:** each decision, the user's answer, and the reason they gave.
- **Assumptions** made along the way.
- **Open risks.**
- **Disagreements:** where your recommendation differs from the user's choice, and why.

Do not act on it until the user confirms you have reached a shared understanding.
