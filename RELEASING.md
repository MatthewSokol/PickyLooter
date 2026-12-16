# Releasing PickyLooter

Versions are plain `X.Y.Z` and come from a lightweight `vX.Y.Z` tag on `main` (the `.toc` says
`@project-version@`). Changes go under `## [Unreleased]` in `CHANGELOG.md`; dev-routine's `pipeline.js candidate`
makes each unit of work's version. A mod's first full release is **1.0.0**: betas before it are 0.x, and to promote
the first, make `candidate 1.0.0` from the same code, ship it as a Beta, and promote that.

## Shipping: a tag uploads to CurseForge

Pushing a `vX.Y.Z` tag that's on main runs `.github/workflows/release.yml`: the offline checks, `package.ps1` under
pwsh, both zip checks (`tools/verify-zip.ps1`, `tools/check-zip.js`), then `tools/cf-upload.js` uploads the zip to
CurseForge project 1840675 with that version's `CHANGELOG.md` section. Names come from `tools/addon.json`.
A manual run, or a branch push that touches the release files, is a dry run: nothing is uploaded.

Needs, once: the `CF_API_KEY` secret (a CurseForge API token: GitHub, Settings, Secrets and variables, Actions;
only you handle it) and the variables `CF_GAME_VERSION=1.60.1` (WoW Forever) and `CF_RELEASE_TYPE=beta`. Keep
CurseForge's GitHub packaging webhook disconnected: one uploader only. Push tags by name (`git push origin vX.Y.Z`).

**Beta, then promote:** every candidate ships as a **Beta** (`CF_RELEASE_TYPE` stays `beta`), pushed by Claude once
its beta rows pass (your standing OK, unless the check shows a blocking bug). A Beta reaches only players who opt
in (CurseForge app or WowUp: the addon's release type or channel set to Beta). After each upload the workflow makes
a GitHub prerelease for the tag with the zip and a `CurseForge file: <id>` line, since CurseForge's API can't list
a project's files. **Promoting** that Beta to Release needs your go-ahead, and keeps the same file and version:
`gh workflow run promote.yml -f version=x.y.z -f dry_run=false` (`.github/workflows/promote.yml`) finds the id in
the GitHub release, switches the CurseForge file to Release (`tools/cf-promote.js`, the upload API's
`update-file`) and marks the GitHub release as a full release. Its default dry run only finds the id and checks the
token.

After an upload, the run's summary says what's left by hand: pasting `docs/curseforge-description.md` when the
README changed (regenerate it with `node tools/cf-description.js`), and images on the project's Images tab: put each one's CurseForge URL in `docs/cf-images.json`, then regenerate.

**While PickyLooter is parked, push no tags.**
