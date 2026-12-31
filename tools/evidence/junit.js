// Puts the results of the packages and of the UI tests into one JUnit file, which it prints.
// Usage: node junit.js <test results of Xcode as JSON> … <JUnit file of a package> …
import { readFileSync } from "node:fs";
import { basename } from "node:path";

const paths = process.argv.slice(2);
const results = paths.filter((path) => path.endsWith(".json"));
const files = paths.filter((path) => !path.endsWith(".json"));

// XML has no form for most control characters, and Xcode colours some messages with them.
const text = (value) =>
  value
    .replace(/[^\P{Cc}\t\n\r]/gu, "")
    .replace(/[&<>"]/g, (character) => `&#${character.charCodeAt(0)};`);

// Xcode nests plans, bundles and suites, and puts what went wrong below the test.
const casesOf = (node, suite = "") =>
  node.nodeType === "Test Case"
    ? [{ ...node, suite }]
    : (node.children ?? []).flatMap((child) => casesOf(child, node.name));

const messagesOf = ({ nodeType, name, children = [] }) => [
  ...(nodeType === "Failure Message" ? [name] : []),
  ...children.flatMap(messagesOf),
];

// The name of a UI test cannot hold brackets, so its criteria stand there as SR…AK…. In their full form
// ReqSeq finds each of them and refuses one that does not exist.
const nameOf = (test) =>
  text(test.name.replace(/\(\)$/, "").replace(/SR([0-9a-f]+)AK([0-9a-z]+)/g, "[SR-$1/AK-$2]"));

// Only a plain pass counts as one, so a result that this does not know is a failure.
const outcome = (test) => {
  if (test.result === "Passed") return "";
  if (test.result === "Skipped") return "<skipped/>";
  return `<failure message="${text([test.result, ...messagesOf(test)].join("\n"))}"/>`;
};

// Some UI tests run on two devices, so the name of the file tells them apart.
const suiteOfApp = (file) => {
  const name = `CalendarHoursUITests ${basename(file, ".json")}`;
  const tests = JSON.parse(readFileSync(file, "utf8")).testNodes.flatMap((node) => casesOf(node));
  const lines = tests.map((test) => {
    const seconds = test.durationInSeconds ?? 0;
    return `<testcase classname="${text(test.suite)}" name="${nameOf(test)}" time="${seconds}">${outcome(test)}</testcase>`;
  });
  return [`<testsuite name="${text(name)}" tests="${tests.length}">`, ...lines, "</testsuite>"];
};

// Swift gives the suite of every package the same name. The copy that is tested lies in a build folder
// itself, so only the last one in the path is that of the package.
const suiteOfPackage = (file) => {
  const [suite] = readFileSync(file, "utf8").match(/<testsuite .*<\/testsuite>/s);
  const [, name] = file.match(/([^/]+)\/\.build\/[^/]+$/);
  return suite.replace(/name="[^"]*"/, `name="${name}"`);
};

const suites = [...files.map(suiteOfPackage), ...results.flatMap(suiteOfApp)];
console.log(['<?xml version="1.0" encoding="UTF-8"?>', "<testsuites>", ...suites, "</testsuites>"].join("\n"));
