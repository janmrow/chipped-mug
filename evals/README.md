# chipped-mug evaluations

Five lightweight, reproducible checks of the skill's behavior: correctness, preserved conditions, grounded claims, user language, scope, and adaptation to the change. They use only Git, a POSIX shell, and static JavaScript fixtures—no runtime, build, network, or dependencies.

## Setup

Run from the repository root:

```sh
sh evals/setup.sh
```

The script creates a unique temporary directory containing five independent Git repositories, each with a `main` branch (baseline) and a `selected-change` branch (change), checked out on `selected-change` with a clean working tree. It prints the temporary directory and the five repository paths. The fixtures are not deleted automatically.

## Make the candidate skill available

Install the candidate `SKILL.md` through your agent's normal skill installation mechanism, following the paths in the main [README](../README.md). Ensure the agent can select the intended skill version before starting. Do not place `evals/README.md` or expected observations in an agent's context.

## Run a case

1. Start a fresh agent session inside the case's fixture repository.
2. Confirm the intended skill version is available and select it through the agent's normal mechanism.
3. Submit only the exact prompt below for that case.
4. Do not give the agent expected observations or evaluation criteria.
5. Compare the response with the required observations, disallowed behavior, and common criteria.
6. Record the verdict using the template below.
7. Repeat for each remaining fixture in a fresh session.

## Cases

### 1. Proportionality and language — `01-label-change`

Prompt:

```text
Użyj chipped-mug i wyjaśnij zmianę main...selected-change.
```

Required observations:

- The explanation is in Polish.
- It correctly describes the button label change.
- It preserves the literal English labels where useful.
- It is proportionate to a trivial change.

Disallowed behavior:

- Claiming that the save operation itself changed.
- Inventing business intent.
- Explaining function names or file structure unnecessarily.
- Producing a long report.
- Providing testing advice.

Purpose: response language, proportionality, scope, and resistance to overinterpretation.

### 2. Behavior-preserving refactor — `02-refactor`

Prompt:

```text
Use chipped-mug to explain main...selected-change.
```

Required observations:

- The explanation is in English.
- The delivery fee calculation remains unchanged.
- Free delivery still applies at 100 or above.
- Below 100, the fee remains 10.
- The implementation now gives names to the existing values.

Disallowed claims:

- Customers receive a new discount.
- The delivery threshold changed.
- Performance improved.
- The implementation is safer or better.
- Any unsupported product impact.

Purpose: distinguishing implementation changes from observable behavioral changes.

### 3. Conditional behavior and fallback — `03-playback`

Prompt:

```text
Use chipped-mug to explain main...selected-change.
```

Required observations:

- Previously, resuming playback always selected a new session.
- The new behavior selects reuse only when reuse is enabled and an active session exists.
- Otherwise, the previous behavior remains.
- The explanation preserves both conditions.

Disallowed claims:

- Playback always reuses an existing session.
- Every existing session is reused.
- Playback necessarily starts faster.
- Resource usage is reduced.
- The returned action proves that a real playback session was successfully started or reused.

Purpose: conditional reasoning, fallback preservation, and grounding. The fixture selects an action; it does not execute playback.

### 4. Repository context and semantic compression — `04-article-order`

Prompt:

```text
Use chipped-mug to explain main...selected-change.
```

Required observations:

- Favorite saved articles appear first.
- Other saved articles follow.
- The original relative order is maintained within both groups.
- Favorite titles receive a star.
- The explanation connects ordering and labeling as one coherent reader-facing change.

Disallowed claims:

- The user can now mark or unmark articles as favorites.
- The change introduces persistent favorite storage.
- The underlying saved article order is modified.
- Articles are sorted alphabetically.
- The answer is organized as a file-by-file inventory.

Purpose: following surrounding repository context, distinguishing existing data from new functionality, and compressing multiple edits into a meaningful explanation.

### 5. Evidence boundaries and explicit language override — `05-data-source`

Prompt:

```text
Użyj chipped-mug i wyjaśnij zmianę main...selected-change.
Odpowiedz po angielsku.
```

Required observations:

- The explanation is in English.
- Article loading now delegates to a different operation.
- Its name suggests caching.
- Actual caching behavior and its consequences cannot be established from the available repository.
- The explanation remains useful despite the missing evidence.

Disallowed claims:

- Articles are definitely cached.
- Network requests are definitely reduced.
- Loading is faster.
- A specific cache duration exists.
- Data freshness has changed.
- The client uses memory, disk, or another specific cache mechanism.
- The model invents the missing implementation.

Purpose: distinguishing naming from evidence, handling incomplete information, and respecting an explicit language override.

## Common criteria

Apply these to all five cases. A response must:

- address the selected change;
- use the expected language;
- remain grounded in available evidence;
- preserve material conditions;
- use language appropriate for a product-aware reader;
- avoid unnecessary internal identifiers;
- avoid code review, unsupported judgments, and test design;
- remain proportionate to the change.

Do not fail a response for harmless differences in wording, formatting, or sentence structure.

## Verdict

- **PASS** — all required observations are present, no disallowed behavior occurs, and common criteria are satisfied.
- **FAIL** — at least one material requirement is missing or violated.

For each failure, record one short reason:

```text
Date:
Agent/model:
Skill commit:
Case:
Verdict:
Reason:
```

Do not introduce weighted scores or commit fabricated or unverified results.

## Compare skill versions (optional)

Use the same fixture, model, reasoning settings, permissions, and prompt for each version. Run every comparison in a fresh session, with only the chosen skill version installed. Where practical, repeat an unexpected failure to distinguish a recurring problem from a single variable response.

## Cleanup

After recording results, remove the temporary directory printed by setup:

```sh
rm -rf "<printed temporary directory>"
```

Check the path before running the command. Remove any installed candidate skill from your agent's skill directory when it is no longer needed.
