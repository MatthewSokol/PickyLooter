// Tests tools/release-check.js against a fake WoW folder: two green cases and four that must fail, plus the install-time rule on its own.
//   node tools/test-gate.js
const fs = require("fs"), path = require("path"), os = require("os"), { spawnSync } = require("child_process");

const root = path.join(__dirname, "..");
const now = Math.floor(Date.now() / 1000);
const pad = (n) => String(n).padStart(2, "0");
const bgTime = (d) => `${d.getFullYear()}/${pad(d.getMonth() + 1)}/${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`;

function fakeWow({ journal, errors = [], futureFiles = false }) {
  const wow = fs.mkdtempSync(path.join(os.tmpdir(), "pickylooter-gate-"));
  const addon = path.join(wow, "_forever_", "Interface", "AddOns", "PickyLooter");
  fs.mkdirSync(addon, { recursive: true });
  for (const f of fs.readdirSync(path.join(root, "PickyLooter"))) {
    if (fs.statSync(path.join(root, "PickyLooter", f)).isDirectory()) { // Media: copied as is (binary)
      fs.cpSync(path.join(root, "PickyLooter", f), path.join(addon, f), { recursive: true });
      continue;
    }
    let text = fs.readFileSync(path.join(root, "PickyLooter", f), "utf8");
    if (f.endsWith(".toc")) text = text.replace("@project-version@", "v9.9.9-test");
    fs.writeFileSync(path.join(addon, f), text);
    // Like a zip install: modified times from the zip, hours in the future
    if (futureFiles) fs.utimesSync(path.join(addon, f), now + 8 * 3600, now + 8 * 3600);
  }
  const sv = path.join(wow, "_forever_", "WTF", "Account", "ACCOUNT1", "SavedVariables");
  fs.mkdirSync(sv, { recursive: true });
  const entry = (e) => `{ t = ${e.t || now + 5}, v = "${e.v || "v9.9.9-test"}", step = "${e.step}", ok = ${e.ok !== false}, info = "a\\"b" },`;
  fs.writeFileSync(path.join(sv, "PickyLooter.lua"), `PickyLooterDB = {\n  enabled = true,\n  journal = {\n${journal.map(entry).join("\n")}\n  },\n}\n`);
  const err = (e) => `{ message = [[${e.message}]], stack = [[${e.stack || ""}]], time = "${e.time || bgTime(new Date((now + 5) * 1000))}", session = 1 },`;
  fs.writeFileSync(path.join(sv, "!BugGrabber.lua"), `BugGrabberDB = { session = 1, errors = {\n${errors.map(err).join("\n")}\n} }\n`);
  return wow;
}

const good = [{ step: "smoke-login" }, { step: "smoke-selftest" }, { step: "acc-loot-worth" }];
const otherError = { message: "Interface/AddOns/OtherAddon/x.lua:1: oops", stack: "Interface/AddOns/OtherAddon/x.lua:1" };
const cases = [
  ["green: journal for this build, only other addons' errors", { journal: good, errors: [otherError] }, 0],
  ["green: zip install with modified times hours ahead", { journal: good, futureFiles: true }, 0],
  ["red: journal only from an older version", { journal: good.map((e) => ({ ...e, v: "v1.0.0" })) }, 1],
  ["red: journal written before the install", { journal: good.map((e) => ({ ...e, t: now - 3600 })) }, 1],
  ["red: self-test failed", { journal: [{ step: "smoke-login" }, { step: "smoke-selftest", ok: false }] }, 1],
  ["red: a PickyLooter Lua error since the install", { journal: good,
    errors: [{ message: "Interface/AddOns/PickyLooter/PickyLooter.lua:10: attempt to index nil", stack: "" }] }, 1],
];

let failed = 0;
for (const [name, setup, want] of cases) {
  const wow = fakeWow(setup);
  const r = spawnSync(process.execPath, [path.join(__dirname, "release-check.js"), "--wow", wow], { encoding: "utf8" });
  const ok = r.status === want;
  if (!ok) failed++;
  console.log(`${ok ? "ok  " : "FAIL"}  ${name} (exit ${r.status}, want ${want})`);
  if (!ok) console.log(r.stdout + r.stderr);
  fs.rmSync(wow, { recursive: true, force: true });
}
// The install time of one file, from stats a real file system can't be made to show here (Windows keeps an old
// creation time when an install overwrites a file; a zip install brings modified times from the future).
const { fileInstallTime } = require("./install-time");
const t = Date.now(), day = 86400000;
const timeCases = [
  ["overwrite install: old creation time, fresh modified time", { birthtimeMs: t - 30 * day, mtimeMs: t - 10000 }, t - 10000],
  ["zip install: modified time hours ahead", { birthtimeMs: t - 10000, mtimeMs: t + 8 * 3600000 }, t - 10000],
  ["fresh install", { birthtimeMs: t - 10000, mtimeMs: t - 12000 }, t - 10000],
  ["no creation time on this file system", { birthtimeMs: 0, mtimeMs: t - 10000 }, t - 10000],
];
for (const [name, st, want] of timeCases) {
  const got = fileInstallTime(st, t), ok = got === want;
  if (!ok) failed++;
  console.log(`${ok ? "ok  " : "FAIL"}  install time, ${name}${ok ? "" : ` (got ${got - t} ms from now, want ${want - t})`}`);
}
console.log(`\n${cases.length + timeCases.length} gate cases, ${failed} failure(s)`);
process.exit(failed ? 1 : 0);
