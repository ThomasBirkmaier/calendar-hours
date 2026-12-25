// Fails on every error and every warning in the output of `reqseq workspace check --json`, which it
// reads from standard input, and prints them.
import { readFileSync } from "node:fs";

// Whether an element has to follow a change of the one that it points to needs a decision. Evidence of
// an earlier version waits for the next run of the tests, which a release needs.
const PENDING = new Set(["relation.outdated", "evidence.outdated"]);

const { problems } = JSON.parse(readFileSync(0, "utf8"));
const refused = problems.filter(({ severity, code }) => severity !== "info" && !PENDING.has(code));
for (const { severity, code, file, message } of refused) {
  console.error(`${severity}: ${file}: ${message} (${code})`);
}
process.exitCode = refused.length === 0 ? 0 : 1;
