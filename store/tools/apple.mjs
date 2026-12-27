// Asks App Store Connect. The access comes from ~/.appstoreconnect, as in tools/release.sh, and nothing
// of it is printed.
import { createPrivateKey, sign } from "node:crypto";
import { readFileSync, readdirSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";

export const APP = "6851829435";
const access = join(homedir(), ".appstoreconnect");
const lines = readdirSync(access)
  .filter((name) => name.endsWith(".env"))
  .flatMap((name) => readFileSync(join(access, name), "utf8").split("\n"));
const credential = (name) => {
  const line = lines.find((one) => one.startsWith(`${name}=`));
  if (!line) throw new Error(`${name} is missing`);
  return line.slice(name.length + 1).replace(/["' \r]/g, "");
};
const keyID = credential("ASC_KEY_ID");
const issuer = credential("ASC_ISSUER_ID");
const key = createPrivateKey(readFileSync(join(access, "private_keys", `AuthKey_${keyID}.p8`)));

const token = () => {
  const part = (value) => Buffer.from(JSON.stringify(value)).toString("base64url");
  const now = Math.floor(Date.now() / 1000);
  const body = `${part({ alg: "ES256", kid: keyID, typ: "JWT" })}.${part({
    iss: issuer,
    iat: now,
    exp: now + 600,
    aud: "appstoreconnect-v1",
  })}`;
  const signature = sign("sha256", Buffer.from(body), { key, dsaEncoding: "ieee-p1363" });
  return `${body}.${signature.toString("base64url")}`;
};

export const ask = async (method, path, data, included) => {
  const answer = await fetch(`https://api.appstoreconnect.apple.com${path}`, {
    method,
    headers: { authorization: `Bearer ${token()}`, "content-type": "application/json" },
    body: data && JSON.stringify({ data, included }),
  });
  const text = await answer.text();
  if (!answer.ok) {
    const errors = JSON.parse(text || "{}").errors ?? [];
    throw new Error(`${method} ${path}: ${answer.status} ${errors.map((e) => e.detail).join("; ")}`);
  }
  return text ? JSON.parse(text) : {};
};
export const get = (path) => ask("GET", path);

export const versions = async () => (await get(`/v1/apps/${APP}/appStoreVersions?limit=20`)).data;
export const infos = async () => (await get(`/v1/apps/${APP}/appInfos`)).data;
export const isDraft = ({ attributes: a }) =>
  [a.appVersionState, a.appStoreState, a.state].includes("PREPARE_FOR_SUBMISSION");

export const change = async (type, id, attributes, relationships) => {
  await ask("PATCH", `/v1/${type}/${id}`, { type, id, attributes, relationships });
  console.log("entered:", type, Object.keys({ ...attributes, ...relationships }).join(", "));
};

// The price in the United States that somebody has set, or none.
export const prices = async () => {
  const query = "include=appPricePoint&filter[territory]=USA";
  const answer = await get(`/v1/appPriceSchedules/${APP}/manualPrices?${query}`).catch(() => ({}));
  return (answer.included ?? []).map((one) => one.attributes.customerPrice);
};
