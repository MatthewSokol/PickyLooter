// Prints one version's section of CHANGELOG.md (without its heading), for the CurseForge file's changelog.
//   node tools/changelog-section.js 0.0.1 > dist/PickyLooter-0.0.1-changelog.md
// A dry-run test build (a version with no section yet) gets the Unreleased section instead.
const fs = require("fs"), path = require("path");
const version = process.argv[2];
if (!version) { console.error("usage: node tools/changelog-section.js <version>"); process.exit(1); }
const text = fs.readFileSync(path.join(__dirname, "..", "CHANGELOG.md"), "utf8").replace(/\r\n/g, "\n");
const sections = text.split(/^## /m).slice(1);
const esc = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
const pick = (name) => sections.find((s) => new RegExp(`^\\[${esc(name)}\\]`).test(s));
const section = pick(version) || pick("Unreleased");
if (!section) { console.error(`CHANGELOG.md has no section for ${version}`); process.exit(1); }
const body = section.split("\n").slice(1).join("\n").trim();
process.stdout.write((body || "No player-facing changes.") + "\n");
