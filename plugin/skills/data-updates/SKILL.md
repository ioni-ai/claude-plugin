---
name: data-updates
description: "Change structured IONI data safely: facility information, suppliers, materials, products, product groups, process steps, hazards, and operational tasks. Use when the user asks to add, update, correct, import, or undo changes to that data."
---

# Data updates

Structured data is changed in one change set. IONI turns the source text into records, applies each action in order, and can undo the whole set.

## Steps

1. Call `data_update_guide` before any change. It lists the actions that can change IONI data, the IDs you need, ordering rules, and an index of existing product groups, steps, and materials.
2. Collect the source: the text, a document, or the user's words. Pass the source in `content`.
3. Build the proposal in plain words: what will be created or changed, and why. Get an explicit yes. Show each planned change.
4. Call `data_apply_actions` with:
   - `title`: a short summary of the change set
   - `request`: what the user asked for, in their words
   - `message`: the proposal you showed the user
   - `content`: the source text
   - `actions`: the actions in the order the guide requires
5. Report the result per action: what was created or updated, with the `url` for each. Show the `url` so the user can check it in IONI. Facility information is `/facility` and the HACCP team is `/facility?tab=haccp`.
6. To undo a change set, call `data_revert_actions` with its `taskId`, and `subtaskIds` for only some actions. Confirm first.

## Rules

- Follow the ordering rules from `data_update_guide`. For example, process steps and hazards come before operational tasks that use them.
- Use the existing IDs from the guide. Do not invent IDs.
- Do not change what the source does not state. Ask for missing details such as owners, limits, or specifications. For process-step hazards, include hazards inferred from documented controls; see the `digital-haccp` skill.
- Do not apply a change set without a yes from the user.
- For process steps, pass the source documents that state the steps, hazards, controls, specifications, and governing procedures, including ingredient, packaging, sanitation, labeling, storage, and shipping documents. Include hazards named in the HACCP draft and hazards inferred from those supporting documents. Mark inferred hazards as proposed. A missing risk rating is not a reason to omit a hazard. Include the hazards. Link a document only when it is used to perform, check, or record that step. Do not link the HACCP plan, process flow, product descriptions, or bills of materials. Linking and hazard-review rules are in the `digital-haccp` skill.
- For HACCP plan edits and flowcharts, the `digital-haccp` skill has the detailed rules. For recurring checks, use `facility-setup`.
