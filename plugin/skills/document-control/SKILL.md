---
name: document-control
description: "Connect and sync QMS/DMS documents from Google Drive, OneDrive, SharePoint, or a local folder into IONI; upload document versions with compliance metadata; check the review queue; and apply confirmed document reviews. Use when the user asks to sync, upload, import, index, or review documents, or asks what needs review."
---

# Document control

IONI keeps one record per document with its version, status, review date, and expiry. Files stay where they are. IONI reads them and tracks changes.

## Steps

1. Call `onboarding_status`. Check `cloudIntegrations`, `computerFolder`, and `documents`.
2. Ask where the files are: Google Drive, OneDrive, SharePoint, or a folder on this computer.
3. For cloud storage:
   - If the integration is not connected, send `links.settingsUrl`, tell the user to click + in Settings to add it, and wait.
   - Call `document_sync_cloud` with `action: "start"`. Poll with `action: "status"` about every 30 seconds until `sync.status` is `completed`.
4. For a folder on the user's computer:
   - **Never ask the user to type a folder path, and never ask them to copy files into a folder.** The user picks their own folder in Finder or File Explorer, and IONI syncs from that folder.
   - **ChatGPT:** continue only when this chat was started inside a project that has the user's food-safety documents folder attached, and you can see the documents in it. A chat's own working folder is not that folder. If you see only empty working folders (for example `outputs` or `work`), or no documents, the chat is not in such a project. Then stop, send the user this message, and wait:
     > To connect a local folder, this chat must run inside a ChatGPT project that has your food-safety documents folder attached. A folder can't be added to a chat that is already open.
     >
     > 1. Open the ChatGPT desktop app.
     > 2. In the sidebar, open **Projects** and create a new project.
     > 3. Attach the folder that contains your food-safety documents. Finder or File Explorer opens so you can choose it.
     > 4. Start a new chat inside that project.
     > 5. In that chat, say "Connect my documents folder to IONI".
     >    If you already have a project with that folder attached, skip steps 2 and 3 and start a new chat inside that project.
   - **Claude:** in the Claude desktop app, add the folder from the message box (+, then Add folder).
   - **Web or mobile:** local folders aren't available there. Switch to the desktop app, or use cloud storage instead.
   - Once the project folder is attached and the documents are visible, list its top-level subfolders and propose which to skip (for example logs, archive, raw specs). Then ask once and wait for a yes:
     > I will connect this folder, read the food-safety documents, and upload them to IONI. Do you approve connecting the folder and uploading the documents to IONI?
   - After that yes, call `document_connect_folder` with that folder's path and `excludePaths`. Use the path yourself. Do not ask the user for it.
   - Build a listing of DMS/QMS files (`path`, `size`, `mtime`) and call `document_sync_folder`. It returns `needsBytes` (files that changed) and `archivedCount`.
   - For each path in `needsBytes`, read the file and call `document_put_file` with `path`, the same `mtime`, `category`, `type`, and `description`. Add `version`, `status`, `reviewedAt`, `reviewedByName`, `nextReviewAt`, and `expiresAt` only when the file itself records them.
   - Default to direct upload. If the file is 2 MB (2,097,152 bytes) or smaller, always pass `contentBase64`. Do not omit it to avoid Base64 in the tool call.
   - Only if the file is over 2 MB, call `document_put_file` without `contentBase64`. It returns an `uploadUrl`. PUT the raw bytes there. That PUT is part of the upload the user already approved. Files over 20 MB cannot be uploaded. Do not ask again for each file.
5. Call `document_review_queue` and report: changed documents, new documents, documents due for review, and expired or expiring documents. Cite each document by its local `path` or cloud `sourceUrl` so the user can open the file. Use the IONI `url` only for compliance metadata.
6. Apply reviews with `document_update` only after the user confirms the list. Use `reviewed: true` only if the user says they reviewed the document or the file records its approval. Pass `reviewedAt` (the approval date from the file) and `reviewedByName` when the file names the approver.

## Rules

- Do not add document-control blocks to local files (version tables, draft labels, approval lines). Only read and index them.
- Do not change `status` to `obsolete` or `archived` without the user asking.
- When you mention a document, cite the file itself: local `path` in the attached folder, or cloud `sourceUrl`. Share the IONI document `url` only so the user can check compliance history. IONI document pages do not show the file.
- Do not infer dates, versions, or approvers. Use only what the file records.
