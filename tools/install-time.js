// When one installed file was put there, in ms, for the release gate (wow-mod-dev 1.18.1):
// - its creation time, for a fresh install. A reinstall that overwrites files on Windows keeps their old creation
//   time, so that alone would date it too early;
// - its modified time, unless that's in the future: a zip install keeps the zip's modified times, local time with
//   no zone, so 00:00 UTC dates can unpack hours ahead.
// The newest of the two counts; the gate takes the newest over all files.
function fileInstallTime(st, now = Date.now()) {
  return Math.max(st.birthtimeMs || 0, st.mtimeMs <= now ? st.mtimeMs : 0);
}
module.exports = { fileInstallTime };
