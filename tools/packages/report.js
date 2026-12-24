// Reads the coverage report that `swift test` writes with llvm-cov.
import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

/**
 * Lists the Swift files of a folder with their text and with the regions that the report counts.
 * The regions are missing for a file that the report does not name.
 */
export function swiftFiles(report, folder) {
  const { files } = JSON.parse(readFileSync(report, "utf8")).data[0];
  return readdirSync(folder, { recursive: true })
    .filter((name) => name.endsWith(".swift"))
    .map((name) => {
      const path = join(folder, name);
      const reported = files.find(({ filename }) => filename.endsWith(`/${path}`));
      return { path, text: readFileSync(path, "utf8"), regions: reported?.segments.map(region) };
    });
}

/** Names each `#if` in the files: the report says nothing about code that this build leaves out. */
export function conditions(files) {
  return files.flatMap(({ path, text }) =>
    text
      .split("\n")
      .flatMap((line, index) =>
        /^\s*#if\b/.test(line) ? [`a build can leave out the code at ${path}:${index + 1}`] : [],
      ),
  );
}

/** Prints each problem and makes the script fail when there is one. */
export function report(problems) {
  for (const problem of new Set(problems)) {
    console.error(`error: ${problem}`);
  }
  process.exitCode = problems.length === 0 ? 0 : 1;
}

function region([line, column, count, hasCount, , isGap]) {
  return { line, column, count: hasCount && !isGap ? count : undefined };
}
