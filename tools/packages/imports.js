// Fails when a target imports something that it does not declare, or when anything comes from outside
// this repository. A build finds a package that nobody declared if another one needs it as well.
// Usage: node imports.js <project of the app> <manifest as JSON> …
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { dirname, join, relative } from "node:path";
import { report } from "./report.js";

// The modules of Apple that the code may use. None of them opens a connection by itself but
// Foundation and SwiftUI, and the check `network` looks for the calls that do.
const LISTED = new Set([
  ...["AppIntents", "EventKit", "Foundation", "OSLog", "ObjectiveC", "Observation", "SwiftUI"],
  ...["AppKit", "CoreGraphics", "QuartzCore", "Synchronization", "Testing", "UIKit", "WidgetKit"],
  ...["XCTest", "XCUIAutomation", "os"],
]);

// Attributes, the access and the kind of a single declaration can stand around the word.
const IMPORT =
  /^[ \t]*(?:@\w+(?:\([^)]*\))?\s+)*(?:[a-z]+\s+)?import\W+(?:[a-z]+\s+(?=\w+\.))?(\w+)/gm;

/** Reads JSON that may have commas before closing brackets, as Xcode writes it. */
function read(path) {
  return JSON.parse(readFileSync(path, "utf8").replace(/,(?=\s*[\]}])/g, ""));
}

/** Tells whether a path leads out of this repository, where nothing checks what it holds. */
function isOutside(path) {
  return relative("", path).startsWith("..");
}

/** Names the imports in the folder of a target that are neither declared nor listed. */
function undeclared(folder, declared) {
  if (!existsSync(folder)) return [`there is no folder ${folder} for the target`];
  const files = readdirSync(folder, { recursive: true }).filter((name) => name.endsWith(".swift"));
  return files.flatMap((name) => {
    const path = join(folder, name);
    const imports = [...readFileSync(path, "utf8").matchAll(IMPORT)].map(([, module]) => module);
    return imports
      .filter((module) => !LISTED.has(module) && !declared.includes(module))
      .map((module) => `${path} imports ${module}, which its target does not declare`);
  });
}

function inApp(path) {
  const { packages, targets } = read(path);
  const app = dirname(dirname(path));
  const foreign = packages.filter(
    ({ kind, path: folder }) => kind !== "local" || isOutside(join(app, folder)),
  );
  return [
    ...foreign.map((dependency) => `${path}: ${JSON.stringify(dependency)} comes from outside`),
    ...targets.flatMap(({ name, "package-product-members": products = [] }) =>
      undeclared(join(app, name), products.map((product) => product["product-name"])),
    ),
  ];
}

function inPackage(path) {
  const { packageKind, dependencies, targets } = read(path);
  const folder = relative("", packageKind.root[0]);
  const foreign = dependencies.filter(
    ({ fileSystem }) => !fileSystem || isOutside(fileSystem[0].path),
  );
  return [
    ...foreign.map((dependency) => `${folder}: ${JSON.stringify(dependency)} comes from outside`),
    ...targets.flatMap(({ name, type, dependencies: declared }) =>
      undeclared(
        join(folder, type === "test" ? "Tests" : "Sources", name),
        declared.map((dependency) => Object.values(dependency)[0][0]),
      ),
    ),
  ];
}

const [project, ...manifests] = process.argv.slice(2);
report([...inApp(project), ...manifests.flatMap(inPackage)]);
