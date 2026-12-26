---
name: digital-haccp
description: "Build, complete, read, update, and validate the digital HACCP plan in IONI, including facility and team data, product groups, process steps, hazards and CCP/OPRP controls, the process flowchart, and closing validation gaps. Use when the user asks to build, complete, check, fix, or validate their HACCP plan or flowchart, or asks what to do next on the HACCP plan."
---

# Digital HACCP

The HACCP plan lives in IONI as facility data, a HACCP team, product groups, process steps with hazards, linked documents, and a flowchart. Remaining work comes from HACCP validation, not from a separate document review.

Complete the plan with this loop:

1. Add documents to IONI.
2. Put the plan data in IONI.
3. Run `haccp_validate`.
4. Fix the gaps validation reports.
5. Re-run validation on the fixed requirements.
6. Repeat until every requirement is green: `implemented` or `mostly_implemented`.

When the user asks what to do next, how to complete the plan, or what remains, follow that loop. `haccp_plan` completion % is plan-data completeness, not the gap list. Do not write a separate gap table from the documents, and do not start a consulting questionnaire in place of validation.

## Complete the plan

1. Call `onboarding_status`. If documents are not in IONI, use the `document-control` skill first.
2. Call `haccp_plan` with no arguments. If facility, team, product groups, or process steps are missing, build them as in **Build the plan from documents**.
3. If a validation is not already running, call `haccp_validate` with no arguments. Poll `haccp_validation_status` about every 30 seconds while `status` is `inProgress`.
4. Report each requirement with its status and coverage score. Start with the lowest scores. Share the validation `url`.
5. For each requirement that is not green, call `haccp_validation_status` with `requirementId` and follow the recommendations. Each recommendation is one of:
   - `kind: create` or `update`: a document to write or edit. Draft it, get the user's approval, upload with `document_put_file`, then link it with `haccp_update` `linkedDocuments` only on the process steps that document governs. Pass `contentBase64` when the file is 2 MB or smaller. If the file is over 2 MB and the tool returns `uploadUrl`, PUT the raw bytes there.
   - `kind: data`: plan data to fix. Use `haccp_update`, `haccp_flowchart`, or `data_apply_actions`.
6. If a recommendation needs a fact the documents do not give, such as a time, temperature, limit, or responsible person, ask for that fact. Do not invent it, and do not add extra questions beyond the validation findings.
7. After fixes, call `haccp_validate` with `requirementIds` to recheck only those requirements. New or changed steps and groups created after the validation started need a new full validation.
8. Repeat from step 4 until every requirement is `implemented` or `mostly_implemented`. Then report that the validation is green and share the validation `url`.

## Build the plan from documents

Use this when the plan is empty or incomplete. After the first populate, continue with **Complete the plan**.

1. Fill the facility and team first. Call `haccp_update` with `facility`, `registrationNumber`, and `team`. Ask for anything the documents do not state.
2. For each product group:
   - Call `haccp_plan` with `productGroupId` to read its process steps, hazards, linked documents, and current flowchart.
   - Read every uploaded document that can support the hazard analysis, not only the HACCP draft: process flow, product description, bill of materials, ingredient and packaging specifications, SOPs, sanitation and environmental monitoring, allergen and labeling, storage and shipping, forms, and records. Reading a document is not a reason to link it.
   - Complete the hazard review in **Identify hazards** before the first save of process steps. The HACCP draft's assessed-hazard table is a starting list, not the complete list.
   - Propose each step with every documented and inferred hazard, any recorded risk level (PRP, SOP, MOD, OPRP, CCP), critical limit, monitoring detail, and the documents that govern that step. Mark a CCP or OPRP only with a specific control and limit from the documents or from the user.
   - Show the proposal and get a yes. Then call `haccp_update` with `productGroups` or `processSteps`. Save each step with its full hazard list and `linkedDocuments` together. Do not save a name-only step when the documents support hazards for that step.
   - After saving, call `haccp_plan` with `productGroupId`. If any proposed hazard is missing, add it before calling the plan populated. Do not wait for the user to notice missing hazards.
3. Flowchart: call `haccp_flowchart` with the complete `steps` and `arrows` for the product group. Every existing step must be in `steps` or `removeStepIds`, or the call fails. Get the current chart first from `haccp_plan`. Show the chart to the user before saving.

## Identify hazards

Do this review in the first data-adding run, before process steps are saved.

Include both kinds of hazard:

- Documented: a document names the hazard, or names a pathogen, foreign material, allergen, or other hazard with a test, limit, or control.
- Inferred: a documented control, specification, or requirement exists to prevent a hazard that the HACCP draft did not list. Examples: a jar spec that rejects chips, cracks, and inclusions implies glass fragments; a milk declaration and label approval imply undeclared milk from incorrect labeling; sanitation and environmental monitoring at filling imply Listeria; refrigerated shipping implies pathogen growth in transit; an ingredient spec that requires Salmonella testing implies Salmonella on that ingredient.

In the proposal, mark each hazard as documented or inferred, and name the document that supports it. Inferred hazards are proposed for assessment. They are not approved conclusions from the documents.

A missing likelihood, severity, or risk level is not a reason to leave a hazard out. Include the hazard, say which ratings the documents do not give, and ask. Do not invent a CCP, critical limit, temperature, time, or responsible person.

## Link documents to process steps

HACCP validation of a process step reads only that step's linked documents. The HACCP report lists those files as the step's references. Analyze Documents on the step uses the same list. Link a document so the validator can see how this step is performed, checked, or recorded.

Read vs link: use the HACCP plan, process flow, product descriptions, bills of materials, and other supporting files to identify hazards. Do not link them to a step for that reason.

Link a document only when someone uses it at this step:

- the SOP or procedure for performing the step
- the specification checked at the step
- the form or record completed at the step
- the monitoring or CCP procedure for a check done at the step

A mention of the step is not enough. A bill of materials is not linked to weighing just because weighing uses the recipe. Link an ingredient specification to receiving when receiving checks that specification. Link a jar specification to jar preparation when that step inspects the jars.

Leave unlinked on every step: HACCP plan, process flow, product descriptions, bills of materials, facility profile, GMP policy, training matrix, supplier approval, recall procedure, and other plant-wide files that do not tell someone how to perform, check, or record this step.

One SOP may govern several steps. Link it to each of those steps. Link a form pack only to the steps whose forms are completed there. `haccp_update` `linkedDocuments` replaces the whole list. To unlink, send only the IDs to keep.

In the proposal, list each step with the documents to link and one reason each document is used at that step. After saving, call `haccp_plan` with `productGroupId` and check every step. Remove any document that fails the test above.

## Rules

- Remaining HACCP work is the validation loop in **Complete the plan**. Do not replace it with an independent gap review.
- Do not invent critical limits, temperatures, times, or responsible people. Take them from documents or ask.
- Do not treat the HACCP draft as the only hazard source. Include hazards inferred from supporting documents. See **Identify hazards**.
- Do not omit a hazard because its risk rating is missing, and do not call the plan populated until the first-run hazard review is saved and confirmed.
- Link a document to a process step only when it is used to perform, check, or record that step. See **Link documents to process steps**.
- Do not save a plan change or flowchart until the user confirms the proposal.
- Share the HACCP links from results (`productUrl`, `hazardsUrl`, `flowchartUrl`) so the user can see each change. Facility and team links from these tools go to `/haccp`.
- When you mention a linked or evidence document, cite its local `path` or cloud `sourceUrl`. Use the IONI document `url` only for compliance metadata.
- A high coverage score does not replace the user's review of the plan.
