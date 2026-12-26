// Prints what breaks the promise of the homepage: "They set no cookies, count no visits and load
// nothing from other hosts." Takes the files of the page; the first folder of each is the page.
// A link may lead elsewhere. An address of the page itself has to exist, also in a tag for services
// that show the page.
import { readFileSync } from "node:fs";
import path from "node:path";

const OWN = "https://thomasbirkmaier.github.io/calendar-hours/";
const LOADS = new Set(["src", "href", "xlink:href", "srcset", "poster", "data", "action"]);
const COMMENT = { ".html": /<!--.*?-->/gs, ".svg": /<!--.*?-->/gs, ".css": /\/\*.*?\*\//gs };
const TAG = /<([a-z][\w-]*)((?:\s+[^\s=>/]+(?:\s*=\s*(?:"[^"]*"|'[^']*'|[^\s>]+))?)*)\s*\/?>/gi;
const ATTRIBUTE = /([^\s=]+)\s*=\s*(?:"([^"]*)"|'([^']*)'|(\S+))/g;
const INNER = /<(script|style)\b[^>]*>(.*?)<\/\1>/gis;
const STYLE = /url\(\s*["']?([^"')]+)|@import\s+["']([^"']+)/gi;
const CONNECTS = new RegExp(
  "https?:|[\"'`]//|\\b(?:fetch|importScripts|import)\\s*\\(|\\b(?:XMLHttpRequest|WebSocket|" +
    "WebTransport|EventSource|RTCPeerConnection|sendBeacon|Image|Worker|SharedWorker)\\b",
);
const KEEPS = /\b(?:cookie|cookieStore|localStorage|sessionStorage|indexedDB|caches|serviceWorker)\b/;

const files = process.argv.slice(2);
const known = new Set(files);
const found = [];

function address(file, text) {
  const own = text.startsWith(OWN) ? text.slice(OWN.length) : text;
  const [name] = own.split(/[?#]/);
  if (/^(?:[a-z][a-z\d+.-]*:|\/\/)/i.test(own)) {
    if (!own.startsWith("data:")) found.push(`${file}: loads from elsewhere: ${text}`);
    return;
  }
  if (name === "") return;
  const [root] = file.split("/");
  const place = own === text ? path.posix.join(path.posix.dirname(file), name) : `${root}/${name}`;
  if (name.startsWith("/") || !known.has(place)) found.push(`${file}: there is no ${text}`);
}

function style(file, text) {
  for (const [, url, sheet] of text.matchAll(STYLE)) address(file, (url ?? sheet).trim());
}

function script(file, text) {
  for (const line of text.split("\n")) {
    const connects = line.match(CONNECTS);
    const keeps = line.match(KEEPS);
    if (connects) found.push(`${file}: opens a connection: ${connects[0]}: ${line.trim()}`);
    if (keeps) found.push(`${file}: keeps something on the device: ${keeps[0]}: ${line.trim()}`);
  }
}

function page(file, text) {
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
      else if (name === "http-equiv") found.push(`${file}: speaks for the server: ${value}`);
      else if (value.startsWith(OWN)) address(file, value);
    }
  }
}

const READ = { ".html": page, ".svg": page, ".css": style, ".js": script };
for (const file of files) {
  const kind = path.extname(file);
  READ[kind]?.(file, readFileSync(file, "utf8").replace(COMMENT[kind] ?? /$^/, ""));
}
for (const one of found) console.error(one);
process.exitCode = found.length > 0 ? 1 : 0;
