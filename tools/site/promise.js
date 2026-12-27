// Prints what breaks the promise of the homepage: "They set no cookies, count no visits and load
// nothing from other hosts." Takes the files of the page; the first folder of each is the page.
// A link may lead elsewhere. An address of the page itself has to exist, also in a tag for services
// that show the page. Each page also carries a policy with which the browser itself refuses the rest,
// such as an address that a script puts together.
import { readFileSync } from "node:fs";
import path from "node:path";

const OWN = "https://thomasbirkmaier.github.io/calendar-hours/";
const POLICY =
  "default-src 'none'; img-src 'self' data:; style-src 'self' 'unsafe-inline'; " +
  "script-src 'self'; base-uri 'none'; form-action 'none'";
const PICTURES = new Set([".avif", ".webp", ".png"]);
const LOADS = new Set(["src", "href", "xlink:href", "srcset", "poster", "data", "action"]);
const COMMENT = { ".html": /<!--.*?-->/gs, ".svg": /<!--.*?-->/gs, ".css": /\/\*.*?\*\//gs };
const TAG = /<([a-z][\w-]*)((?:\s+[^\s=>/]+(?:\s*=\s*(?:"[^"]*"|'[^']*'|[^\s>"'][^\s>]*))?)*)\s*\/?>/gi;
const ATTRIBUTE = /([^\s=]+)\s*=\s*(?:"([^"]*)"|'([^']*)'|(\S+))/g;
const INNER = /<(script|style)\b[^>]*>(.*?)<\/\1>/gis;
const STYLE = /url\(\s*["']?([^"')]+)|@import\s*["']([^"']+)/gi;
const LINK = /(<a\s(?:[^>]*\s)?href\s*=\s*)(?:"[^"]*"|'[^']*')/gi;
const NAMESPACE = /\sxmlns(?::\w+)?\s*=\s*(?:"[^"]*"|'[^']*')/gi;
const HOST = /(?:[a-z][a-z\d+.-]*:)?\/\/[^\s"'<>()]+/gi;
const CONNECTS = new RegExp(
  "https?:|[\"'`]//|\\b(?:fetch|importScripts|import)\\s*\\(|\\b(?:XMLHttpRequest|WebSocket|" +
    "WebTransport|EventSource|RTCPeerConnection|sendBeacon|Image|Worker|SharedWorker)\\b",
);
const KEEPS = /\b(?:cookie|cookieStore|localStorage|sessionStorage|indexedDB|caches|serviceWorker)\b/;

const files = process.argv.slice(2);
const known = new Set(files);
const found = new Set();

function address(file, text) {
  const own = text.startsWith(OWN) ? text.slice(OWN.length) : text;
  const [name] = own.split(/[?#]/);
  if (/^(?:[a-z][a-z\d+.-]*:|\/\/)/i.test(own)) {
    if (!own.startsWith("data:")) found.add(`${file}: loads from elsewhere: ${text}`);
    return;
  }
  if (name === "") return;
  const [root] = file.split("/");
  const place = own === text ? path.posix.join(path.posix.dirname(file), name) : `${root}/${name}`;
  if (name.startsWith("/") || !known.has(place)) found.add(`${file}: there is no ${text}`);
}

// Another host may stand in a link only, whatever the attribute or the function of a style is called.
function hosts(file, text) {
  for (const [one] of text.replace(LINK, "$1").replace(NAMESPACE, "").matchAll(HOST)) {
    if (!one.startsWith(OWN)) found.add(`${file}: loads from elsewhere: ${one}`);
  }
}

function style(file, text) {
  for (const [, url, sheet] of text.matchAll(STYLE)) address(file, (url ?? sheet).trim());
}

function script(file, text) {
  for (const line of text.split("\n")) {
    const connects = line.match(CONNECTS);
    const keeps = line.match(KEEPS);
    if (connects) found.add(`${file}: opens a connection: ${connects[0]}: ${line.trim()}`);
    if (keeps) found.add(`${file}: keeps something on the device: ${keeps[0]}: ${line.trim()}`);
  }
}

function policy(file, tag, value) {
  const [, content] = tag.match(/\scontent="([^"]*)"/) ?? [];
  if (value === "Content-Security-Policy" && content === POLICY) return true;
  found.add(`${file}: speaks for the server: ${value}: ${content}`);
  return false;
}

function page(file, text) {
  let isHeld = !file.endsWith(".html");
  for (const [, kind, inner] of text.matchAll(INNER)) {
    (kind.toLowerCase() === "style" ? style : script)(file, inner);
  }
  for (const [, tag, attributes] of text.matchAll(TAG)) {
    for (const [, key, ...values] of attributes.matchAll(ATTRIBUTE)) {
      const name = key.toLowerCase();
      const value = values.find((one) => one !== undefined).trim();
      if (name === "srcset") {
        for (const one of value.split(",")) address(file, one.trim().split(/\s/)[0]);
      } else if (LOADS.has(name)) {
        const leads = tag.toLowerCase() === "a" && !value.startsWith(OWN) && /^[a-z]+:/i.test(value);
        if (!leads || /^javascript:/i.test(value)) address(file, value);
      } else if (name === "style") style(file, value);
      else if (name.startsWith("on")) script(file, value);
      else if (name === "http-equiv") isHeld = policy(file, attributes, value) || isHeld;
      else if (value.startsWith(OWN)) address(file, value);
    }
  }
  if (!isHeld) found.add(`${file}: has no policy that keeps the browser from other hosts`);
}

const READ = { ".html": page, ".svg": page, ".css": style, ".js": script };
for (const file of files) {
  const kind = path.extname(file);
  if (PICTURES.has(kind)) continue;
  if (!(kind in READ)) {
    found.add(`${file}: nobody reads what this kind of file loads`);
    continue;
  }
  const source = readFileSync(file, "utf8");
  const text = kind in COMMENT ? source.replace(COMMENT[kind], "") : source;
  READ[kind](file, text);
  if (kind !== ".js") hosts(file, text);
}
for (const one of found) console.error(one);
process.exitCode = found.size > 0 ? 1 : 0;
