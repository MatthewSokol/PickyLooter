// Uploads a release zip to CurseForge, for the project in the TOC's X-Curse-Project-ID (or the CF_PROJECT_ID
// variable). CF_RELEASE_TYPE (a GitHub repository variable: release, beta or alpha; default beta: every candidate
// ships as a Beta, and a Release promotes it with your go-ahead) picks how it's listed.
// Used by .github/workflows/release.yml (copied from Waterboy Reimagined's):
//   node tools/cf-upload.js <zip> --version x.y.z --changelog <md> [--dry-run]
// Env: CF_API_KEY, a CurseForge API token (a GitHub secret). The game versions: CF_GAME_VERSION, names on
// CurseForge, comma-separated (WoW Forever is 1.60.1), or CF_GAME_VERSION_ID, ids (GitHub repository
// variables). Without either it lists the game versions.
// --dry-run checks the token and the game versions and uploads nothing; before the CF_API_KEY secret exists it
// says so and passes, so a dry run on a branch isn't red while the secret is pending.
const fs = require("fs"), path = require("path");
const A = require("./addon.json"); // folder, displayName, repo
const args = process.argv.slice(2);
const opt = (k) => { const i = args.indexOf(k); return i >= 0 ? args[i + 1] : undefined; };
const fail = (m) => { console.error("cf-upload: " + m); process.exit(1); };
const zip = args[0], version = opt("--version"), changelog = opt("--changelog"), dry = args.includes("--dry-run");
if (!zip || !fs.existsSync(zip) || !version || !changelog || !fs.existsSync(changelog))
  fail("usage: node tools/cf-upload.js <zip> --version x.y.z --changelog <md> [--dry-run]");
const toc = fs.readFileSync(path.join(__dirname, "..", A.folder, A.folder + ".toc"), "utf8");
const project = (process.env.CF_PROJECT_ID || "").trim() || (toc.match(/^## X-Curse-Project-ID:\s*(\d+)/m) || [])[1];
if (!project) fail("no project id: add ## X-Curse-Project-ID to the TOC, or set the CF_PROJECT_ID variable");
const token = process.env.CF_API_KEY;
if (!token && dry) {
  console.log(`::warning::Dry run: the CF_API_KEY secret isn't set yet, so the token and game versions weren't checked (project ${project}).`);
  process.exit(0);
}
if (!token) fail("CF_API_KEY is not set (GitHub: Settings > Secrets and variables > Actions > Secrets)");
const releaseType = (process.env.CF_RELEASE_TYPE || "beta").trim().toLowerCase();
if (!["release", "beta", "alpha"].includes(releaseType)) fail(`CF_RELEASE_TYPE "${releaseType}": use release, beta or alpha`);
const API = "https://wow.curseforge.com/api", headers = { "X-Api-Token": token };

async function get(p) {
  const r = await fetch(API + p, { headers });
  if (!r.ok) fail(`GET ${p}: ${r.status} ${(await r.text()).slice(0, 300)}`);
  return r.json();
}

async function gameVersions() {
  const byId = process.env.CF_GAME_VERSION_ID, want = process.env.CF_GAME_VERSION;
  const [types, versions] = await Promise.all([get("/game/version-types"), get("/game/versions")]);
  if (byId) {
    const ids = byId.split(",").map((s) => Number(s.trim()));
    const missing = ids.filter((id) => !versions.some((v) => v.id === id));
    if (missing.length) fail("CF_GAME_VERSION_ID has unknown ids: " + missing.join(", "));
    return ids;
  }
  // One or more names, comma-separated (WoW Forever 1.60.1, plus Classic Era's when that's wanted too).
  const names = (want || "").split(",").map((s) => s.trim()).filter(Boolean);
  const found = names.map((n) => versions.filter((v) => v.name === n || v.slug === n));
  if (names.length && found.every((h) => h.length === 1)) return found.map((h) => h[0].id);
  const hits = found.find((h) => h.length !== 1) || [];
  console.log("Game versions, the newest 4 of each type. Set the repository variable CF_GAME_VERSION to a name");
  console.log("(or CF_GAME_VERSION_ID to an id):");
  for (const t of types) {
    const of = versions.filter((v) => v.gameVersionTypeID === t.id).sort((a, b) => b.id - a.id).slice(0, 4);
    if (of.length) console.log(`  ${t.name}: ` + of.map((v) => `${v.name} (${v.id})`).join(", "));
  }
  fail(want ? `CF_GAME_VERSION "${want}" matches ${hits.length} game versions` : "CF_GAME_VERSION is not set");
}

(async () => {
  const ids = await gameVersions();
  const metadata = {
    changelog: fs.readFileSync(changelog, "utf8"), changelogType: "markdown",
    displayName: `${A.displayName} ${version}` + (releaseType === "release" ? "" : ` (${releaseType[0].toUpperCase()}${releaseType.slice(1)})`),
    gameVersions: ids, releaseType,
  };
  console.log(`Project ${project}, game version ids ${ids.join(", ")}, as ${releaseType}: ${metadata.displayName}, ${path.basename(zip)}, ${fs.statSync(zip).size} bytes`);
  if (dry) { console.log("Dry run: token and game version OK, nothing uploaded."); return; }
  const form = new FormData();
  form.append("metadata", JSON.stringify(metadata));
  form.append("file", new Blob([fs.readFileSync(zip)]), path.basename(zip));
  const r = await fetch(`${API}/projects/${project}/upload-file`, { method: "POST", headers, body: form });
  const body = await r.text();
  if (!r.ok) fail(`upload: ${r.status} ${body.slice(0, 500)}`);
  const fileId = JSON.parse(body).id;
  console.log(`Uploaded as ${releaseType}, file id ${fileId}. CurseForge reviews it before players get it.`);
  // CurseForge's upload API can't list a project's files, so keep the id: the workflow puts it in the GitHub
  // release, where promote.yml finds it
  if (process.env.GITHUB_OUTPUT) fs.appendFileSync(process.env.GITHUB_OUTPUT, `file_id=${fileId}\n`);
})().catch((e) => fail(e.stack || String(e)));
