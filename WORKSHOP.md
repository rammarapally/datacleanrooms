# Rebuild the lab from first principles

**Starting question** — Two businesses can agree on a match key but cannot exchange service notes. Which support theme should they investigate? Determine first whether either side can answer independently. If a simpler aggregate share already works, say so.

## First pass · SQL grain

One row means one person in each input. Imagine three exposure keys A, B, C and three support records A, A, B. A plain join makes three rows for only two people. A filter on the number of rows can therefore appear to meet a privacy threshold while counting the same person twice.

1. Before running 01, predict the inner-join count from the two ranges. Why do the last four partner keys fail to match?
2. Change one key in your own temporary fixture to repeat another. Compare total rows to distinct non-null keys. Stop before releasing the result.
3. Restore the fixture. Write the aggregation from memory. Explain the difference between filtering records with WHERE and filtering groups with HAVING.

**Pass condition** — State the grain, derive the two released counts, and explain why a missing result does not prove zero.

## Second pass · Snowpark

Look only at the expected result. In the Python handler in 03, implement the logic again with these operations.

| Operation | Why it exists | Failure to inject |
|---|---|---|
| Read the two session tables | Represent each input as a DataFrame | Select the wrong schema in a fresh session |
| Aggregate total and distinct keys | Reject missing and repeated people | Duplicate one ticket or null a key |
| Join on the common key | Produce matched pairs inside Snowflake | Change the synthetic prefix on one side |
| Group by topic and apply the floor | Limit what the handler receives | Put exactly nine, then ten people in a topic |
| Collect and compare with the fixture | Trigger execution and detect regressions | Exchange two labels to change the count |

The transformations construct a plan. An action such as collect requests the result. Collecting raw inputs would pull unnecessary data into the handler. The function performs two small input checks and one output check. In a production design, validate against consistent snapshots to prevent inputs changing between actions. A party in a real collaboration must validate its own inputs independently.

**Pass condition** — Describe the query plan, demonstrate a real error and explain why a SQL-only implementation would also be reasonable. Save the actual error privately.

## Third pass · AI evaluation

Write three fresh examples without inspecting the model. Include an ambiguous one, such as “I cannot activate service and was already charged.” Decide with a reviewer how to handle multiple intents before scoring. Treat the supplied twelve phrases as regression cases, separate from the new evaluation set.

For coverage, precision is correct coverage predictions divided by all coverage predictions. Recall divides the same numerator by all true coverage examples. Report a zero denominator as undefined. When false negatives are costly, review missed cases per class. When routing errors are costly, review false positives. Store one inference per distinct approved input and model configuration.

**Pass condition** — Explain one model mistake, one taxonomy problem and one reason to keep deterministic SQL for counting.

## Fourth pass · Collaboration API

From a blank page, name the owner, two data providers and only runner. Walk through the worksheets as two people. Keep the two account contexts separate. State whether you are reading the specification or showing a real result. Do not claim that the SQL rehearsal enforces clean-room policy.

- Describe what the provider can see before joining and when to decline the invitation.
- Identify which fields leave the partner's local labeling stage. Explain why a deterministic hash alone is insufficient.
- Explain what a fixed template prevents and what it cannot prevent. Consider repeated comparisons against slightly different datasets.
- If the two parties disagree on key format, test known fictional inputs independently before blaming the match rate.

**Pass condition** — Give a one-minute business summary and a five-minute technical walkthrough. Change the scenario from telecom to retail without rewriting the whole design.

## Record one experiment at a time

| Date | Mode | Prediction | Observed result | Failure and fix | Next review |
|---|---|---|---|---|---|
| | Local / Snowpark / Cortex / DCR | | | | |

Return after 1, 3, 7, 14 and 30 days. Start with the failure you previously needed help to resolve. Mark the answer independent, prompted or incomplete. Remove any account details before publishing a result.
