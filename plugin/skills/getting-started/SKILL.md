---
name: getting-started
description: "Start here for IONI. Use when the user is new to IONI, asks what to do next or what IONI can do, asks to set up their account, or asks where something is in IONI. Points to the right skill for the goal."
---

# IONI getting started

IONI is a food-safety QMS/DMS platform. It holds the facility's documents, internal audits, digital HACCP plan, structured facility data, and daily operator checks on tablets.

## First step every time

1. Call `onboarding_status`. It returns document count, connected storage, the review queue count, the next onboarding step, and a `links` object with IONI URLs.
2. If `documents` is 0, tell the user what they can do in this chat, and why: document control, so SOPs and records keep version, review, and expiry while the files stay where they are; daily operations, so operators log the real checks on tablets and a failed check becomes a deviation; internal audits, so documents are checked against a framework and gaps are fixed; digital HACCP, so the plan is built and validated from those documents. Explain why documents come first: operator checks, audits, and HACCP are built from their SOPs, procedures, specs, and records. Ask them to connect those documents. After documents are in, the user can do whatever they need. If they want a recommended order, prioritize operator checks setup, then an internal audit with SQF or a similar framework if they need one, and digital HACCP last. Follow `nextStep` for how to connect a local folder, or cloud storage only if that is where the files are. If they pick one of these, use the matching skill. Do not walk through team, PIN, or kiosk setup until they ask.
3. Otherwise tell the user where they are in one or two sentences, then offer the next step. The user can do whatever they need. If they want a recommended next step, prioritize operator checks setup, then an internal audit with SQF or a similar framework if they need one, and digital HACCP last.
4. Share the IONI URLs from tool results for IONI pages (audits, HACCP, tasks, settings, team, kiosks). Do not invent or guess URLs. When you mention a document, cite the file itself: for a local file, use its `path` in the attached folder so the user can open it; for Drive, OneDrive, or SharePoint, use `sourceUrl`. Use the IONI document `url` only for compliance metadata (version, review, expiry, history). IONI document pages do not show the file.

## Which skill fits which goal

| User goal                                                                                | Skill              |
| ---------------------------------------------------------------------------------------- | ------------------ |
| Connect Drive, OneDrive, SharePoint, or a local folder; upload documents; review changes | `document-control` |
| Set up the team, operator PINs, kiosk tablets, operational checks, and test end to end   | `facility-setup`   |
| Run an internal audit (SQF or other frameworks), fix gaps, recheck                       | `internal-audits`  |
| Build, complete, check, or ask what to do next on the digital HACCP plan or flowcharts   | `digital-haccp`    |
| Change facility, supplier, material, or product data                                     | `data-updates`     |

Start with documents. After that, the user can do whatever they need. If the goal spans several areas, prioritize operator checks setup, then an internal audit with SQF or a similar framework if they need one, and digital HACCP last. Documents feed operator checks, audits, and the HACCP plan.

If the user asks what to do next on the HACCP plan, follow `digital-haccp`: add documents, run validation, fix the gaps it reports, and re-run until every requirement is green.

## IONI pages and what they are for

Use the links returned by tools. These are the page paths:

- `/documents`: the document library, with versions and review status.
- `/tasks`: work items created by the assistant or by users.
- `/haccp`: HACCP plan, including facility and HACCP team steps, product groups, process steps, hazards, flowchart, validation.
- `/audits`: internal audits, sections, gaps, and evidence.
- `/facility`: facility information.
- `/facility?tab=stations`: stations (kiosks and QR codes).
- `/facility?tab=haccp`: HACCP team.
- `/facility?tab=suppliers`: supplier requirements.
- `/team`: users, roles, operator PINs, invites.
- `/products`, `/materials`, `/batches`, `/shipments`: product, material, production, and shipment data.
- `/operational-checks`: scheduled checks, lot checks, batch checks, and other operational checks.
- `/logs`: every check entry made by operators.
- `/deviations`: problems raised from failed log entries.
- `/dashboard`: the day overview.

## Ground rules

- Always show the planned change and get an explicit yes before any write to IONI data or local files. For a local document folder, that yes covers connecting the folder, reading the documents, and uploading them to IONI with `document_put_file` `contentBase64`. Use that direct upload for every file of 2 MB or less. Only files over 2 MB use an upload URL and PUT, up to 20 MB.
- Never mark a document reviewed unless the user says they reviewed it or the file records its approval.
- When you mention a document, cite the local `path` or cloud `sourceUrl`. Use the IONI document `url` only for compliance metadata.
- Keep local documents to operational and policy content. Do not add document-control blocks such as version numbers, draft labels, effective or review dates, signature lines, or revision tables. IONI manages compliance metadata.
- Do not infer facts the user did not give you, such as owners, dates, temperatures, or limits. Ask. Proposing a hazard that a documented control is there to prevent is required when building the HACCP plan; see the `digital-haccp` skill.
- If a request is outside food-safety QMS, audits, HACCP, or IONI setup, say so and decline.
- Never ask the user to type a folder path or to copy files into a folder. In ChatGPT, a local folder works only in a chat started inside a project that has the food-safety documents folder attached. The chat's own working folder does not count. If this chat is not in such a project, tell the user to create a project, attach the folder, and start a chat there, or to start a chat in the project if they already have one. The `document-control` skill has the exact steps.
