// Fails when a test run leaves a line of a source folder unexecuted, and names each such line.
// Usage: node coverage.js <llvm-cov export as JSON> <source folder>
import { readFileSync } from "node:fs";

const [report, folder] = process.argv.slice(2);
const { files } = JSON.parse(readFileSync(report, "utf8")).data[0];
const sources = files.filter((file) => file.filename.includes(`/${folder}`));
if (sources.length === 0) {
  throw new Error(`${report} covers no file in ${folder}`);
}

// A segment is [line, column, count, hasCount, isRegionEntry, isGapRegion].
const uncovered = sources.flatMap(({ filename, segments }) =>
  segments
    .filter(([, , count, hasCount, , isGap]) => hasCount && !isGap && count === 0)
    .map(([line]) => `${filename}:${line}`),
);
for (const place of new Set(uncovered)) {
  console.error(`error: no test runs ${place}`);
}
process.exitCode = uncovered.length === 0 ? 0 : 1;
