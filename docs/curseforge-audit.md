# CurseForge audit

Every change made to this project's CurseForge pages through the browser: the plan, the backup, the approvals, what was done and the review. Append only; entries are kept at least 2 weeks (wow-mod-seo `references/curseforge-ui.md` §5).

## 2026-12-19: gallery, description and listing settings (plan section 8)

- **Plan:** CurseForge update plan page, section 8 (project 1840675):
  - 8.2.1 upload `01 - leftover.gif`: title "Only the cheap greys stay", caption "Each slot worth having is taken, one by one; only the cheap greys stay (demo stand-in loot window).", featured
  - 8.2.2 upload `02 - leftover-loot-window.png`: title "What's left on the corpse", caption "What's left on the corpse: only the cheap greys."
  - 8.2.3 upload `03 - leftover-chat.png`: title "Verbose chat logging", caption "Verbose chat logging: each loot slot's decision and why."
  - 8.2.4 upload `04 - minimum-settings.png`: title "The settings", caption "The settings: the minimum in gold, silver and copper and every rule on one page."
  - 8.2.5 upload `05 - full-stack-chat.png`: title "Full-stack value", caption "Full-stack value: a 14c Broken Tooth stacks to 10, worth 1s 40c a bag slot, so it's looted."
  - 8.2.6 upload `06 - chat-report-chat.png`: title "The chat report", caption "The chat report: one cheap grey stack left on the corpse, worth 55c."
  - 8.4.1 Relations: add Incompatible: SpeedyAutoLoot (both loot automatically; live Relations has 0 entries).
- **Approved:** 7 of 7 rows ticked on the plan page and "Proceed with UI driven update" clicked 2026-12-19 18:54 UTC (ticked content matched each row's hash). Then every row of sections 3-15 was approved in chat: "Ok all are approved, run them all then give me the validation page".
- **Backup:** `docs/curseforge-backup/2026-12-19/`: the live description, gallery (images, titles, captions, featured), relations and general settings as read at 19:38 UTC, before any change.
- **Done (2026-12-19, after the backup above; finished by 20:10 UTC):** signed in and on project 1840675 checked first; then:
  - 8.2.1-8.2.6 uploaded 6 (gallery was empty); titles, captions, featured read back (image 6 needed a second Apply)
  - 8.4.1 Speedy AutoLoot (295182, Yuyuli) Incompatible; reload lists it
- **Not done:** nothing skipped.
- **Validation:** pending: the validation page, checked in incognito.

## 2026-12-20: GitHub social link and source (plan section 16)

- **Plan:** CurseForge update plan page, section 16 "GitHub links" (project 1840675): General → Social Links → Add Socials → Github: https://github.com/MatthewSokol/PickyLooter; Source → Source Code: GitHub, https://github.com/MatthewSokol/PickyLooter; Automatic Packaging stays "No automatic packaging". The repo was private; it was made public 2026-12-20 on the user's go-ahead in chat ("Yes, make public"), after a privacy scan of its files, full history, issues, PRs and every committed image (Windows OCR) found no real names, emails, paths or secrets.
- **Approved:** all 15 rows of section 16 ticked and "Proceed with UI driven update" clicked 2026-12-20 17:58 UTC (ticked content matched each row's hash).
- **Backup:** `docs/curseforge-backup/2026-12-20/links.json`: social links and source settings as read at 17:58 UTC, before the change (no social links; source not public).
- **Done (2026-12-20, finished by 18:07 UTC):** sign-in checked first; social link added and General saved ("Changes saved successfully"); source set to GitHub with the repo URL and saved. Read back: social link GitHub (type 13) https://github.com/MatthewSokol/PickyLooter; source host GitHub, https://github.com/MatthewSokol/PickyLooter, no automatic packaging.
- **Not done:** nothing.
- **Validation:** pending: the validation page, checked in incognito.

## 2027-01-02: description, LagLens relation and file name (project 1840675)

- **Plan:** https://claude.ai/artifact/7HSTQCUjorZvWipuGTATEA, rows 1.1, 1.2, 1.3, 1.4:
  - 1.1 replace the description
  - 1.2 LagLens (1888231) as an Optional Dependency by default
  - 1.3 the same on file 1.0.1 (10605121)
  - 1.4 rename that file from "PickyLooter 1.0.1 (Beta)" to "PickyLooter 1.0.1"
- **Approved:** every row ticked and "Proceed with UI driven update" clicked 2027-01-02 02:16:01 UTC; what was ticked matched each row.
- **Backup:** `docs/curseforge-backup/2027-01-02/`: description, summary, relations and newest files, read 02:16:59 UTC, before any change.
- **Done (project id and sign-in checked first):**
  - 1.1 description saved and read back after 02:21:33 UTC: 1216 words the same as `docs/curseforge-description.md` at 583f73b, 9 headings, 6 pictures, no missing links.
  - 1.2 saved and read back 02:22:19 UTC; Speedy AutoLoot stays Incompatible.
  - 1.3 submitted and read back 02:23:32 UTC. Submitting the form re-saved its notes as HTML instead of Markdown; the words are unchanged.
  - 1.4 in the same save, read back 02:23:32 UTC; Release type and game version unchanged.
- **Not done:** nothing.
- **Public pages:** at 02:32 UTC, signed out, the description matched word for word and the relations page listed the new ones.
- **Validation:** https://claude.ai/artifact/PixM95DRUgK2aeUt25GbRp, section 2, pending the user's check.
