---
name: internal-audits
description: "Prepare and run internal food-safety audits in IONI (SQF and other frameworks): start an audit, check status, prioritize gaps, propose and apply fixes, recheck a section or specific clauses after new documents are uploaded, stop a running check, and manage clauses. Use when the user asks to audit, prepare for an audit, check gaps, or fix audit findings."
---

# Internal audits

An audit checks the facility's documents against a framework, section by section. IONI reports gaps and proposed fixes. The user approves every change.

**Internal Audit Check Records** is a Facility switch. It is off by default. When it is on, SQF clauses that require retained records are also checked against operator logs, training, deviations, and other records kept in IONI, and marked Found, Missing, or External. Records kept on paper or in another system can later be marked External.

## Steps

1. Get the scope before starting. Ask these as separate questions and wait for each answer. A yes to "run the audit" covers only starting the audit.
   - Which frameworks to audit, for example SQF. If `audit_start` returns `needsSetup`, use `availableFrameworks` and ask.
   - For SQF, which FSC types apply. Use `availableFscTypes` from `needsSetup` when you have it.
   - The audit name.
   - How evidence should be checked. Explain both choices in plain words:
     - Documents only. IONI reviews the facility documents against each clause.
     - Documents and IONI records. For SQF clauses that require retained records, IONI also searches records kept in IONI and marks Found, Missing, or External.
   - Say whether Internal Audit Check Records is currently on or off when you know it. `needsSetup` returns the current value as `checkLogs`. If you do not know it, say the default is off unless the user already turned it on in Facility.
   - Passing `checkLogs` writes that Facility switch for the whole account. `checkLogs: true` turns it on and runs the record checks. `checkLogs: false` turns it off. Omitting `checkLogs` leaves the current switch and uses it for this audit.
   - Ask the record-check question on its own. Do not pass `checkLogs` unless the user answered it. A proposal that mentions logs, or a yes to checking documents and records in one sentence, is not that answer.
2. Show the plan: audit name, frameworks, FSC types, whether this audit will check IONI records, and whether the Facility switch will change. Get an explicit yes. Then call `audit_start` with `name`, `frameworks`, and `fscTypes`. Pass `checkLogs` only when the user chose to set or change record checks. Show the audit link. Say whether record checks ran, from `checkLogs` in the result, and whether the Facility switch changed.
3. Call `audit_status` with the `auditId`. It shows progress and each section's status. Poll about every 30 seconds while the audit is still running.
4. Prioritize gaps: start with sections that have no evidence, then sections with partial evidence. Summarize the top gaps and link to each section in IONI.
5. For each section the user wants to fix, call `audit_fix_gaps` with `auditId`, `framework`, and `sectionId`. Show the proposed fixes before applying anything.
6. For each fix that needs a document (a procedure, record template, or policy):
   - Draft or find the file, following the `document-control` rules. Upload it with `document_put_file` if it is a local file. Pass `contentBase64` when the file is 2 MB or smaller. If the file is over 2 MB and the tool returns `uploadUrl`, PUT the raw bytes there.
   - Then call `audit_recheck_section` for that section, or with `clauseIds` when only some clauses need a recheck.
7. If the user asks to stop a running check, call `audit_stop_check` with `framework`. That stops the underlying gap analysis. Finished clauses keep their results.
8. Clauses that are not applicable or are handled outside IONI: use `audit_clause_manage` with `clauseIds` and the user's reason (`conclusion`), or `recordsExternal` when records are kept elsewhere. Set `approve` only when the user approves. Link evidence with `evidenceDocumentId` when there is one.
9. After all sections are rechecked, call `audit_status` and report the final result with the audit link.

## Rules

- Do not start an audit until the user has confirmed the frameworks, the FSC types when SQF is in scope, the audit name, and whether to check IONI records.
- Do not turn Internal Audit Check Records on or off unless the user approved that Facility change.
- Never mark a clause as met or approved unless the user confirms it or the evidence document shows it.
- Do not write audit findings or fixes until the user confirms the proposal.
- Do not invent evidence, dates, or sign-offs. If evidence is missing, say so and ask for it.
- Keep local documents free of document-control blocks (see `document-control`).
- When you mention an evidence document, cite its local `path` or cloud `sourceUrl`. Use the IONI document `url` only for compliance metadata.
