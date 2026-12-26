---
name: facility-setup
description: "Set up an IONI account end to end: invite the team and operators, set operator PINs, create kiosk stations for tablets, print QR codes, set up operational checks, and test the whole loop with logs and deviations links. Use when the user asks to set up their team, operators, PINs, kiosks, tablets, QR codes, checks, or wants to test IONI end to end."
---

# Facility setup

Setup runs in this order. Each step ends with IONI links so the user can see the result.

1. Team
2. Kiosk stations (tablets)
3. Operational checks
4. End-to-end test

Ask one or two questions at a time. Run the tool. Share the links.

## 1. Team

1. Call `team_manage` with `action: "list"`. Show each person, their role, whether they have a PIN, and whether an invite is pending. Share `teamUrl`.
2. Ask for the people to add: name, email, and role (`user`, `admin`, or `operator`). Operators on shared tablets need a role of `operator`.
3. Show the plan and get a yes. Call `team_manage` with `action: "invite"` and `members`. An operator can be given a 4-digit PIN at invite, and then no email is sent.
4. For operators without a PIN, ask for a 4-digit PIN for each person, or offer to let them choose one at the tablet. Call `team_manage` with `action: "set_pin"` and `pins`. Use `null` to clear a PIN.
5. Resend invites with `action: "resend_invite"` and `userIds` only if the user asks.
6. Check the `results` array. Report each `failed` item with its reason. Share `teamUrl`.

Never repeat a PIN in a later message unless the user just set it and asks to see it.

## 2. Kiosk stations

1. Call `kiosk_manage` with `action: "list"`. If `needsFacilitySlug` is true, ask the user for a short facility URL name (lowercase letters, digits, hyphens), then pass it as `facilitySlug` on the next write.
2. Ask which tablets exist and what each one is for. For example: "Receiving tablet, default screen receiving" or "Production tablet, default screen batches". Use `deviceMode: "kiosk"` for a shared tablet with PIN login.
3. Show the plan and get a yes. Call `kiosk_manage` with `action: "create"` and `stations`.
4. Share each station's `kioskUrl`. Share `stationsUrl` so the user can print the QR code from the Stations tab.
5. Give the tablet steps from `tabletSetup`: open the kiosk link on the tablet, add it to the home screen, operators tap their name and enter their PIN.

Slugs are set when a station is created and cannot change, because printed QR codes use them. If the user wants a different name, update the name only.

## 3. Operational checks

Any check the user wants is fine. Pre-op and post-op are only examples of scheduled checks. Create the checks they ask for. Some checks need more data before they can run on a tablet.

1. Call `data_update_guide` first. Use its workflow and IDs. Process steps and hazards come before checks that use them.
2. Ask which checks to create. Propose each one in plain words: what is checked, when it appears, who does it, and the limits. Ask for anything the documents do not state. Do not invent limits.
3. Set `trigger` from when the check should appear:
   - `scheduled`: calendar or shift checks. Needs `frequency`: `per_shift`, `daily`, `weekly`, `monthly`, `quarterly`, `semi_annual`, `annual`, or `custom`. `per_shift` also needs `shiftTime`: `shift_start` or `shift_end`. A pre-op check is `per_shift` + `shift_start`. A post-op check is `per_shift` + `shift_end`. These show on the tablet when their window opens. They do not need lots or batches.
   - `on_lot_received`: appears when a raw material lot is received. Optional scope is `materialTypes` and/or `materialIds`. Needs the material to exist. Test it only after a lot is received, in IONI or on a receiving tablet.
   - `on_batch_start`, `on_batch_active`, `on_batch_close`: appear when a production batch is created, becomes in progress, or is completed. Optional scope is product groups, SKUs, or process steps. A batch needs a product group and a finished SKU. If that SKU has an assembly (formula / BOM), the batch uses that recipe and assembly picks the lots. Test these checks only after a batch exists.
   - `manual`: no automatic tablet item. Someone starts the check when it is needed.
4. Facility-wide scheduled checks need no product data. Checks scoped to product groups, steps, or hazards need those records first. Lot checks need materials. Batch checks need a product group and SKU; add the assembly when the batch should consume ingredients.
5. `data_apply_actions` can create checks, product groups, SKUs, materials, and assemblies (`update-product-groups`, then `add-update-product-items`, then `add-update-operational-tasks`). It does not receive lots or create batches. Do that in IONI or on the tablet.
6. Show the change and get a yes. Call `data_apply_actions` with the `add-update-operational-tasks` action. Send that action once per change set.
7. Share `operationalChecksUrl` from `links`. Tell the user which check appears on which tablet, and what still has to happen before a lot or batch check can be logged.

## 4. End-to-end test

Walk the user through this, with a link for each step. Ask them to do the tablet steps while you wait. Test the checks that were created.

Keep the admin session separate from the operator login. Operator PIN login replaces the current browser session. Logs, Deviations, and other admin screens stay hidden until the user is signed in with their own account again.

1. Open the operator screen without replacing the admin session. Prefer the real tablet path:
   - Open `stationsUrl`. Print or open that station's QR code.
   - On the tablet, scan the QR code with the camera. The operator screen opens.
   - Tap the operator name and enter the PIN.
     If there is no tablet, open the kiosk link in a separate browser or an incognito window, then tap the operator name and enter the PIN.
     If they already opened the kiosk in this same browser, they must log out of the operator session and sign back in with their own account before checking admin screens.
2. Open the screen where that check appears. A scheduled check is on Today. A lot check appears after a lot is received. A batch check appears on that batch after the batch event. If the needed lot, SKU, assembly, or batch is missing, set that up first, then continue.
3. They log a passing value, then a failing value on purpose.
4. Open `logsUrl`. Both entries should appear.
5. Open `operationalChecksUrl` to see the check's instances.
6. Open `deviationsUrl`. A deviation is created from the failed log. It can take a short moment to appear.
7. Open `dashboardUrl` for the day overview.

If something does not appear, check the earlier step first. Then say what you expected and what the user sees, and ask them to confirm.

## Rules

- Writes need an admin on the account. If the tool says so, tell the user to ask an admin.
- Show every plan and get a yes before any write.
- Do not invent users, emails, PINs, limits, or station names.
- Share the returned links every time.
