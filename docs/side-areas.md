# Optional side areas (decided 2026-12-05)

The GDD wants at least one optional side area per act (§5), and Brandon asked that each one tie into the story.
**Decided 2026-12-05: Brandon picked every option, so the game gets all 15 side areas (two per act plus the post-game one).** Nothing here is built yet. Every option gives the player something
to do there (a puzzle, a quest, a hunt) plus a story payoff, and most hold a sysadmin note for the notes hunt (§6).

Names use the working names from docs/story-choices.md where they'd appear; swap them if you pick others.

## Act 1: Onboarding (Onboarding Town, Route 1, Patch Town)

| # | Area | Where | What you do there | Story tie |
| --- | --- | --- | --- | --- |
| 1A | **The E-Waste Yard** | Behind the Onboarding Town Help Desk | Sort a junk pile (pick-the-right-cable puzzle) to dig out parts for the Help Desk printer | Where your starter's bin came from. A crate label in the sysadmin's handwriting: "STILL WORKS. DON'T THROW OUT." First hint that someone saved these Forgelings on purpose. |
| 1B | **Patch Town Records Room** | Basement of Patch Town Hall | Find three misfiled folders for a tired clerk | Answers the 3-2-1 in-joke halfway: a dusty poster, "3 copies, 2 media, 1 ___" with the last word torn off. Payoff in Act 3. |

## Act 2: Bad Signal (Route 2, Wi-Fi Dead Zone, Port City)

| # | Area | Where | What you do there | Story tie |
| --- | --- | --- | --- | --- |
| 2A | **Dock 442 Warehouse** | Next to Port 443 in Port City | Sneak past gray-hoodie Phishers (camera cones, like the DevOps cameras) to read a shipping manifest | Ransom is staging gear right beside Pyrewall's dock. The manifest lists "1x CERTIFICATE (PORT 443) - PICKUP PENDING". Sets up the Hexforge pull in Act 5. |
| 2B | **The Signal Tower** | Top of the Wi-Fi Dead Zone | Re-aim three antennas (rotate puzzle) to bring the signal back | The "bad signal" isn't bad signal: a jammer box with a SkyVault asset tag. Kevin is up there too, "just checking his bars" (red herring). |

## Act 3: Legacy (Route 3, The Basement, DevOps Heights)

| # | Area | Where | What you do there | Story tie |
| --- | --- | --- | --- | --- |
| 3A | **The Tape Annex** | Deepest Basement level, past Restorephant's vault | Re-shelve tapes in date order (sorting puzzle) | The full 3-2-1 poster ("1 OFF-SITE"), and the first **fresh** note, dated this week. The player realizes the sysadmin is still around. |
| 3B | **The Staging Server** | A locked room in DevOps Heights | Fix a broken deploy pipeline step by step (choose-the-fix, like the Department puzzles) | The commit history: `temp fix, will clean up later`, then commits from an unknown account at 3 AM. The account's email domain is the vendor's. |

## Act 4: Outage (Route 4, Power Plant)

| # | Area | Where | What you do there | Story tie |
| --- | --- | --- | --- | --- |
| 4A | **Substation 7** | Off Route 4 | Restore power in the right order (breaker sequence) during rolling blackouts | The blackouts were scheduled by a "SkyVault maintenance window". First optional ERR:: Forgeling to clean after the Power Plant reveal; a gentle second cleaning lesson. |
| 4B | **The Break Room** | Inside the Power Plant | Help staff find who keeps unplugging the fridge | Comedy side area that clears Kevin: the security footage shows he was here microwaving fish the whole time. |

## Act 5: Breach (Abandoned Data Center, Cloud Summit, Data Dept)

| # | Area | Where | What you do there | Story tie |
| --- | --- | --- | --- | --- |
| 5A | **Cold Storage** | A side wing of the Abandoned Data Center, near the Hexforge gate | Search crates from the cloud migration | The sysadmin's layoff box (mug, nameplate, a stapler labeled "MINE"). Under it, his last note about `encrypt_for_safekeeping()`. Explains why the forge has a backdoor. |
| 5B | **The Observatory** | A ledge path above Cloud Summit | Follow Clondor's flight path across gusty tiles | Clondor's lookout. You see Port 443's beacon still dark far below, and the off-site copy blinking: "LAST VERIFIED: TODAY". |

## Act 6: Incident Response (SecOps Fortress, Mobile Dept, AI Lab)

| # | Area | Where | What you do there | Story tie |
| --- | --- | --- | --- | --- |
| 6A | **Lockdown Village** | A small town off the SecOps road, encrypted by Ransom | Quest chain: decrypt the Help Desk, the shop, then the school, with Forgelings you've cleaned | The "paid vs. refused" towns from §6: this town paid SkyVault's recovery service and got nothing. |
| 6B | **Honeypot Hollow** | Behind SecOps Fortress | Lure Ransom's Botgeons into a fake network (trap puzzle) | SecOps' trap catches a memo delaying the patch "pending executive review": the clue that points at the insider. |

## Act 7: Restore (final route, HQ Tower)

| # | Area | Where | What you do there | Story tie |
| --- | --- | --- | --- | --- |
| 7A | **The Old Desk** | HQ Tower basement, a forgotten cubicle | Unlock the sysadmin's desk drawer (find the 3 key parts across the tower) | His full name, his rehire paperwork (unsigned), and the last note: "Test your backups." Sets up the epilogue gag. |
| 7B | **The Board Room Annex** | Off the HQ Tower climb | Read the contract file before The Board meeting | The SkyVault contract with the insider's "security review: APPROVED" stamp. Payoff for every clue so far. |

## Post-game

| # | Area | Where | What you do there | Story tie |
| --- | --- | --- | --- | --- |
| PG | **Port 443 Outer Network** | Past Pyrewall's pier, by boat | Trace the code still reaching the forge (the GDD's post-game hook) | Leads to the post-game legendaries and future regions. Pyrewall has to let you through first (catch or beat it). |
