// Shows, or enters, the texts and pictures for the App Store. It never submits and never deletes.
// Usage: node enter.mjs show
//        node enter.mjs offer          (no to every question on age, no price, all countries)
//        node enter.mjs enter <listing.json> <folder with the pictures as PNG>
// The access comes from ~/.appstoreconnect, as in tools/release.sh. Nothing of it is printed.
import { createHash, createPrivateKey, sign } from "node:crypto";
import { readFileSync, readdirSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";

const APP = "6851829435";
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

const ask = async (method, path, data, included) => {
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
const get = (path) => ask("GET", path);

const versions = async () => (await get(`/v1/apps/${APP}/appStoreVersions?limit=20`)).data;
const infos = async () => (await get(`/v1/apps/${APP}/appInfos`)).data;
const isDraft = ({ attributes: a }) =>
  [a.appVersionState, a.appStoreState, a.state].includes("PREPARE_FOR_SUBMISSION");

const show = async () => {
  for (const version of await versions()) {
    console.log("VERSION", version.id, JSON.stringify(version.attributes));
    const { data } = await get(`/v1/appStoreVersions/${version.id}/appStoreVersionLocalizations`);
    for (const one of data) {
      console.log("  TEXTS", one.id, JSON.stringify(one.attributes));
      const sets = await get(`/v1/appStoreVersionLocalizations/${one.id}/appScreenshotSets`);
      for (const set of sets.data) {
        const pictures = await get(`/v1/appScreenshotSets/${set.id}/appScreenshots`);
        console.log("  PICTURES", set.attributes.screenshotDisplayType, pictures.data.length);
      }
    }
    const build = await get(`/v1/appStoreVersions/${version.id}/build`);
    console.log("  BUILD", build.data?.attributes?.version ?? "none");
  }
  for (const info of await infos()) {
    console.log("INFO", info.id, JSON.stringify(info.attributes));
    const { data } = await get(`/v1/appInfos/${info.id}/appInfoLocalizations`);
    for (const one of data) console.log("  TEXTS", one.id, JSON.stringify(one.attributes));
    const age = await get(`/v1/appInfos/${info.id}/ageRatingDeclaration`);
    console.log("  AGE", age.data?.id, JSON.stringify(age.data?.attributes));
    for (const kind of ["primaryCategory", "secondaryCategory"]) {
      const category = await get(`/v1/appInfos/${info.id}/${kind}`);
      console.log(`  ${kind}`, category.data?.id ?? "none");
    }
  }
  const { data: record } = await get(`/v1/apps/${APP}`);
  console.log("APP", JSON.stringify(record.attributes));
  for (const [name, path] of [
    ["PRICE", `/v1/apps/${APP}/appPriceSchedule`],
    ["COUNTRIES", `/v1/apps/${APP}/appAvailabilityV2`],
  ]) {
    const answer = await get(path).catch((error) => ({ error: error.message }));
    console.log(name, JSON.stringify(answer.data?.attributes ?? answer.error ?? "none"));
  }
};

const change = async (type, id, attributes, relationships) => {
  await ask("PATCH", `/v1/${type}/${id}`, { type, id, attributes, relationships });
  console.log("entered:", type, Object.keys({ ...attributes, ...relationships }).join(", "));
};

const upload = async (set, file, name) => {
  const { data: picture } = await ask("POST", "/v1/appScreenshots", {
    type: "appScreenshots",
    attributes: { fileName: name, fileSize: file.length },
    relationships: { appScreenshotSet: { data: { type: "appScreenshotSets", id: set } } },
  });
  for (const part of picture.attributes.uploadOperations) {
    const answer = await fetch(part.url, {
      method: part.method,
      headers: Object.fromEntries(part.requestHeaders.map((one) => [one.name, one.value])),
      body: file.subarray(part.offset, part.offset + part.length),
    });
    if (!answer.ok) throw new Error(`the upload of ${name} ended with ${answer.status}`);
  }
  await ask("PATCH", `/v1/appScreenshots/${picture.id}`, {
    type: "appScreenshots",
    id: picture.id,
    attributes: {
      uploaded: true,
      sourceFileChecksum: createHash("md5").update(file).digest("hex"),
    },
  });
  console.log("  picture", name);
};

const enterPictures = async (localization, type, names, folder) => {
  const sets = await get(`/v1/appStoreVersionLocalizations/${localization}/appScreenshotSets`);
  let set = sets.data.find((one) => one.attributes.screenshotDisplayType === type)?.id;
  if (set) {
    const there = (await get(`/v1/appScreenshotSets/${set}/appScreenshots`)).data;
    if (there.length > 0) {
      console.log(`${type}: ${there.length} pictures are there already, so none is added`);
      return;
    }
  } else {
    const made = await ask("POST", "/v1/appScreenshotSets", {
      type: "appScreenshotSets",
      attributes: { screenshotDisplayType: type },
      relationships: {
        appStoreVersionLocalization: {
          data: { type: "appStoreVersionLocalizations", id: localization },
        },
      },
    });
    set = made.data.id;
  }
  console.log(type);
  for (const name of names) await upload(set, readFileSync(join(folder, name)), name);
};

const enter = async (listing, folder) => {
  const drafts = (await versions()).filter(isDraft);
  for (const platform of ["IOS", "MAC_OS"]) {
    const version = drafts.find((one) => one.attributes.platform === platform);
    if (!version) {
      console.log(`no version for ${platform} is being prepared, so nothing is entered for it`);
      continue;
    }
    console.log("VERSION", platform, version.attributes.versionString);
    await change("appStoreVersions", version.id, {
      copyright: listing.copyright,
      releaseType: "MANUAL",
    });
    const texts = await get(`/v1/appStoreVersions/${version.id}/appStoreVersionLocalizations`);
    const english = texts.data.find((one) => one.attributes.locale === "en-US");
    await change("appStoreVersionLocalizations", english.id, {
      description: listing.description.join("\n"),
      keywords: listing.keywords,
      promotionalText: listing.promotionalText,
      supportUrl: listing.supportUrl,
      marketingUrl: listing.marketingUrl,
    });
    for (const [type, names] of Object.entries(listing.pictures[platform])) {
      await enterPictures(english.id, type, names, folder);
    }
  }
  const info = (await infos()).find(isDraft);
  const { data } = await get(`/v1/appInfos/${info.id}/appInfoLocalizations`);
  await change("appInfoLocalizations", data.find((one) => one.attributes.locale === "en-US").id, {
    subtitle: listing.subtitle,
    privacyPolicyUrl: listing.privacyPolicyUrl,
  });
  const category = (id) => ({ data: { type: "appCategories", id } });
  await change("appInfos", info.id, undefined, {
    primaryCategory: category(listing.primaryCategory),
    secondaryCategory: category(listing.secondaryCategory),
  });
};

const NO = [
  "advertising",
  "ageAssurance",
  "gambling",
  "healthOrWellnessTopics",
  "lootBox",
  "messagingAndChat",
  "parentalControls",
  "unrestrictedWebAccess",
  "userGeneratedContent",
];
const NONE = [
  "alcoholTobaccoOrDrugUseOrReferences",
  "contests",
  "gamblingSimulated",
  "gunsOrOtherWeapons",
  "horrorOrFearThemes",
  "matureOrSuggestiveThemes",
  "medicalOrTreatmentInformation",
  "profanityOrCrudeHumor",
  "sexualContentGraphicAndNudity",
  "sexualContentOrNudity",
  "violenceCartoonOrFantasy",
  "violenceRealistic",
  "violenceRealisticProlongedGraphicOrSadistic",
];

const enterAge = async () => {
  const info = (await infos()).find(isDraft);
  const { data: age } = await get(`/v1/appInfos/${info.id}/ageRatingDeclaration`);
  const asked = Object.keys(age.attributes);
  console.log("not answered here:", asked.filter((one) => ![...NO, ...NONE].includes(one)).join(", "));
  await change("ageRatingDeclarations", age.id, {
    ...Object.fromEntries(NO.filter((one) => asked.includes(one)).map((one) => [one, false])),
    ...Object.fromEntries(NONE.filter((one) => asked.includes(one)).map((one) => [one, "NONE"])),
  });
};

const app = { data: { type: "apps", id: APP } };

const enterPrice = async () => {
  if ((await get(`/v1/apps/${APP}/appPriceSchedule`).catch(() => ({}))).data) {
    console.log("a price is there already, so it stays");
    return;
  }
  const points = await get(`/v1/apps/${APP}/appPricePoints?filter[territory]=USA&limit=200`);
  const free = points.data.find((one) => Number(one.attributes.customerPrice) === 0);
  const price = { type: "appPrices", id: "${free}" };
  await ask(
    "POST",
    "/v1/appPriceSchedules",
    {
      type: "appPriceSchedules",
      relationships: {
        app,
        baseTerritory: { data: { type: "territories", id: "USA" } },
        manualPrices: { data: [price] },
      },
    },
    [
      {
        ...price,
        attributes: { startDate: null, endDate: null },
        relationships: { appPricePoint: { data: { type: "appPricePoints", id: free.id } } },
      },
    ],
  );
  console.log("entered: free");
};

const enterCountries = async () => {
  if ((await get(`/v1/apps/${APP}/appAvailabilityV2`).catch(() => ({}))).data) {
    console.log("countries are chosen already, so they stay");
    return;
  }
  const territories = (await get("/v1/territories?limit=200")).data;
  const entry = (one) => ({ type: "territoryAvailabilities", id: `\${${one.id}}` });
  await ask(
    "POST",
    "/v2/appAvailabilities",
    {
      type: "appAvailabilities",
      attributes: { availableInNewTerritories: true },
      relationships: { app, territoryAvailabilities: { data: territories.map(entry) } },
    },
    territories.map((one) => ({
      ...entry(one),
      attributes: { available: true },
      relationships: { territory: { data: { type: "territories", id: one.id } } },
    })),
  );
  console.log("entered: countries", territories.length);
};

const [mode, file, folder] = process.argv.slice(2);
if (mode === "show") await show();
else if (mode === "offer") {
  await enterAge();
  await enterPrice();
  await enterCountries();
} else if (mode === "enter" && folder) await enter(JSON.parse(readFileSync(file, "utf8")), folder);
else throw new Error("usage: enter.mjs show | offer | enter <listing.json> <folder>");
