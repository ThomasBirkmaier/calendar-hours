// Fails when a test run leaves a line of a source folder unexecuted, and names each such line.
// Usage: node coverage.js <llvm-cov export as JSON> <source folder>
import { relative, sep } from "node:path";
import { conditions, report, swiftFiles } from "./report.js";

const [coverage, folder] = process.argv.slice(2);
const files = swiftFiles(coverage, folder);
const moduleOf = ({ path }) => relative(folder, path).split(sep)[0];
const linked = new Set(files.filter(({ regions }) => regions).map(moduleOf));

// The report leaves out a file without a function, but also a module that no test uses.
const unnamed = files
  .filter((file) => !linked.has(moduleOf(file)))
  .map(({ path }) => `the coverage report does not name ${path}, so no test runs it`);

const uncovered = files.flatMap(({ path, regions = [] }) =>
  regions.filter(({ count }) => count === 0).map(({ line }) => `no test runs ${path}:${line}`),
);
report([...conditions(files), ...unnamed, ...uncovered]);
