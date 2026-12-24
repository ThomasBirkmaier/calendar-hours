// Fails when a test run never evaluates an expectation, and names each one: inside an `if let` that
// finds nothing, after an early return or in a function without `@Test`, it checks nothing.
// Usage: node expectations.js <llvm-cov export as JSON> <test folder>
import { conditions, report, swiftFiles } from "./report.js";

const EXPECTATION = /#(?:expect|require)\b|(?<![.\w])confirmation\s*[({]/g;

/** Lists the places of all expectations in a text, comments left out. */
function expectations(text) {
  return text.split("\n").flatMap((content, index) =>
    // An address holds two slashes as well.
    [...content.replace(/(^|[^:])\/\/.*/, "$1").matchAll(EXPECTATION)].map((found) => ({
      line: index + 1,
      column: found.index + 1,
    })),
  );
}

/** How often the run came by a place: the count of the last region that starts before it. */
function countAt(regions, { line, column }) {
  const started = regions.filter(
    (region) => region.line < line || (region.line === line && region.column <= column),
  );
  return started.at(-1)?.count ?? 0;
}

const [coverage, folder] = process.argv.slice(2);
const files = swiftFiles(coverage, folder);
const unevaluated = files.flatMap(({ path, text, regions = [] }) =>
  expectations(text)
    .filter((place) => countAt(regions, place) === 0)
    .map(({ line }) => `no test evaluates the expectation at ${path}:${line}`),
);
report([...conditions(files), ...unevaluated]);
