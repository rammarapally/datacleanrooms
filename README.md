# What should a telecom support team investigate first?

A carrier ran an outreach campaign. A service partner holds the tickets. Can they identify the leading support theme among matched people while keeping names and free text out of the shared analysis?

**Decision.** Start a coverage investigation. In the synthetic reference data, coverage accounts for 24 matches and billing for 12. Small groups are suppressed. This is a count of matched people, so it cannot establish that the campaign caused a problem or that coverage has the highest incident rate.

**Validation status.** Local SQLite tests cover the release query and a rendered version of the template logic. The Snowflake worksheets are a lab for live validation. No cloud deployment, model accuracy or real customer result is claimed.

```mermaid
flowchart TD
  A["Carrier · one exposure per person"] --> K["Exposure match keys"]
  B["Service partner · synthetic tickets"] --> C["Local labels or Cortex AI_CLASSIFY"]
  C --> D["Validate labels and unique keys"]
  D --> E["Match keys and approved topics"]
  K --> F["Fixed join and group template"]
  E --> F
  F --> G["Topic and count for groups of 10+"]
```

[Guided workshop](WORKSHOP.md) · Rebuild the SQL, explain Snowpark execution, evaluate errors and present the two-party design.

## 1. Run locally in under a minute

From this directory, run `python3 check.py` with Python 3.9 or newer. No packages, account or credentials are required. SQLite substitutes synthetic IDs and local table names. It cannot verify Snowflake privileges, Snowpark execution, model behavior or collaboration policies.

| Fixture | Expected behavior |
|---|---|
| 48 exposed, 44 with tickets, 40 matched | Only coverage 24 and billing 12 appear |
| 9, 10 and 11 matched people | Suppress 9, allow 10 and 11 |
| Null or duplicate match key | Reject input |
| No overlap | Empty result |
| Collaboration template rendered locally | Same counts as the worksheet |

Only an operator with both synthetic inputs should be shown hidden fixture totals. Publishing the overall count alongside released counts could reveal a suppressed cell.

## 2. Rehearse with one Snowflake account

Use a disposable schema, an authorized role and a small warehouse with auto-suspend. Keep the same worksheet session. Run each file in sections, in order, and stop on a failed check. This stage simulates the calculation in ordinary SQL. It supplies no inter-account isolation.

1. [Generate the data and run the baseline](01_rehearsal.sql). Inspect the role and schema first. Confirm 48/48 and 44/44 rows versus unique keys. Compare the two released counts with the local result.
2. [Evaluate AI_CLASSIFY](02_cortex.sql) if available and authorized. Twelve unique phrases go to the function, never IDs or gold labels. Materialize once to avoid repeat inference. Record errors by class, missing predictions and accuracy. Require 12/12 here as a regression check before substituting these labels. If any fail, use the labeled baseline and explain the miss. Twelve invented phrases cannot establish production quality.
3. [Validate with Snowpark Python](03_snowpark.sql). The caller needs procedure creation and package access. Explain why grouping runs in Snowflake and only aggregates reach Python. In a fresh session, rerun 01, duplicate one ticket key in LAB_CASES and call the procedure again. Expect a validation failure. Restart the session to reset.
4. Close the session to discard temporary objects. Restore any changed session parameters if keeping it open. Suspend only a dedicated lab warehouse that you own.

Check regional availability and [Cortex access](https://docs.snowflake.com/en/user-guide/snowflake-cortex/aisql-privileges-and-access) before inference. A common configuration uses USE AI FUNCTIONS and SNOWFLAKE.AI_FUNCTIONS_USER or CORTEX_USER. Use the narrowest approved access. Do not enable cross-region inference by default. Track AI consumption separately from warehouse credits. A statement timeout is not a spending limit.

## 3. Validate the actual Collaboration API

Snowflake [excludes trials from Data Clean Rooms](https://docs.snowflake.com/en/user-guide/cleanrooms/overview). This workflow uses two data providers. Follow the [collaboration API tutorial](https://docs.snowflake.com/en/user-guide/cleanrooms/tutorials/collaboration-basic-api-tutorial) with two eligible Enterprise or higher sandbox accounts in a supported region, DCR installed in both, APP_WH available and SAMOOHA_APP_ROLE or delegated equivalents. Get permission for the pairing and creation of isolated lab objects. Keep all identifiers and query evidence private. The legacy internal-testing workflow is separate.

1. In each account get the sharing ID with `SELECT CURRENT_ORGANIZATION_NAME() || '.' || CURRENT_ACCOUNT_NAME();` Use private worksheet copies to substitute angle brackets. Never commit real identifiers.
2. In [A_owner](native/A_owner.sql), register exposures and a fixed template. Capture both IDs. Initialize with the two approved aliases. Wait for JOINED. Only the brand is an analysis runner.
3. In [B_partner](native/B_partner.sql), use the marked portion of 01 to build the synthetic input locally. For the AI path, perform 02 locally through the evaluation and view definition, excluding the final cross-table query. Review the invitation and template before joining. Link only the two-column dataset to the brand. No raw text, dynamic filters, auto-approval or row-level activation.
4. In [A_run](native/A_run.sql), wait for both registered views. Bind exposure first and topics second. Supply the template ID, run the analysis and compare unordered output. Verify B is absent from the runner list. If a run by B is permitted, stop and review the specification. Save a redacted evidence record.
5. Tear down from A using the commented sequence. Check status on both sides. After unlinking, remove only this lab’s unused registry entries and dedicated databases through your approved process. Verify no shared resources remain. Do not drop the installed app or a shared warehouse.

**Failure drill.** Empty results can mean a key mismatch, genuinely low overlap, or suppression. First validate the synthetic fixture and key encoding independently at each party. Then check approval, offering visibility, mapped view order and the fixed threshold. Never lower the threshold to debug a partner’s data.

## 4. Defend the design

- Why a clean room? Both organizations need a controlled computation. If one party can lawfully send a pre-aggregated answer without an identity join, a simple shared view may suffice.
- Why classify before joining? The partner can bound the vocabulary and evaluate errors locally. The shared layer receives no ticket text. A second model is unnecessary for counting.
- What can go wrong? Deterministic email hashes remain linkable. A fixed minimum group size is a teaching choice and offers no differential privacy guarantee. Production review should cover lawful use, approved matching, deduplication at source, template changes, repeated queries, differencing, output review, retention and incident response.
- How would this scale? Deduplicate new tickets using a stable event ID and a defined time window. Version the taxonomy and store predictions once. Add an independent, representative holdout, per-class recall and human review for ambiguous tickets. Monitor drift, query cost and the fraction withheld before expanding scope.

## Five-minute demo

| Time | Show or ask |
|---|---|
| 0:00–0:40 | Which decision changes, who owns the data, and who may receive the answer? |
| 0:40–1:30 | Draw the two parties, the match boundary and the approved output. State which mode is running. |
| 1:30–2:30 | Run the baseline and explain why a missing topic is ambiguous. |
| 2:30–3:30 | Explain the Snowpark key check and demonstrate a duplicate locally. |
| 3:30–4:20 | Show actual label errors if measured. Otherwise show the evaluation design. |
| 4:20–5:00 | Propose a limited pilot with a privacy reviewer, success criteria and rollback owner. |

**Evidence record to complete privately** — date, mode, input version, checks passed, observed aggregates, correct/12, missing labels, first-run versus warm latency, warehouse credits, AI consumption, failed case, fix, teardown status. For latency report sample count and caching settings. Leave unmeasured fields blank.

[AI_CLASSIFY reference](https://docs.snowflake.com/en/sql-reference/functions/ai_classify) · [Collaboration API](https://docs.snowflake.com/en/user-guide/cleanrooms/collaboration-api-reference) · [Snowpark Python](https://docs.snowflake.com/en/developer-guide/snowpark/python/index)
