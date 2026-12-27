// Shows, or enters, the texts and pictures for the App Store. It never submits and never deletes.
// Usage: node enter.mjs show
//        node enter.mjs offer          (lowest age, no price, all countries, no content of others)
//        node enter.mjs enter <listing.json> <folder with the pictures as PNG>
import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { APP, ask, change, get, infos, isDraft, prices, versions } from "./apple.mjs";
import { offer } from "./offer.mjs";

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
    const review = await get(`/v1/appStoreVersions/${version.id}/appStoreReviewDetail`).catch(() => ({}));
    console.log("  NOTES", review.data?.attributes?.notes?.length ?? 0, "characters");
    console.log("  CONTACT", review.data?.attributes?.contactEmail ? "is there" : "none");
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
  console.log("PRICE", JSON.stringify(await prices()));
  const countries = await get(`/v1/apps/${APP}/appAvailabilityV2`).catch(() => ({}));
  console.log("COUNTRIES", JSON.stringify(countries.data?.attributes ?? "none"));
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
  let there = [];
  if (set) {
    const { data } = await get(`/v1/appScreenshotSets/${set}/appScreenshots`);
    const state = ({ attributes: a }) => a.assetDeliveryState?.state;
    const broken = data.filter((one) => ["AWAITING_UPLOAD", "FAILED"].includes(state(one)));
    if (broken.length > 0) throw new Error(`${type}: ${broken.length} uploads broke off, look first`);
    there = data.map((one) => one.attributes.fileName);
    if (there.some((name, place) => name !== names[place])) {
      throw new Error(`${type}: other pictures are there: ${there.join(", ")}`);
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
  console.log(type, "pictures that are there already:", there.length);
  for (const name of names.slice(there.length)) await upload(set, readFileSync(join(folder, name)), name);
};

// The contact for questions is for the owner of the account to type in.
const enterNotes = async (version, notes) => {
  const path = `/v1/appStoreVersions/${version}/appStoreReviewDetail`;
  const { data: detail } = await get(path).catch(() => ({}));
  const attributes = { notes, demoAccountRequired: false };
  if (detail) {
    await change("appStoreReviewDetails", detail.id, attributes);
    return;
  }
  await ask("POST", "/v1/appStoreReviewDetails", {
    type: "appStoreReviewDetails",
    attributes,
    relationships: { appStoreVersion: { data: { type: "appStoreVersions", id: version } } },
  });
  console.log("entered: notes for the review");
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
    await enterNotes(version.id, listing.reviewNotes.join("\n"));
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

const [mode, file, folder] = process.argv.slice(2);
if (mode === "show") await show();
else if (mode === "offer") await offer();
else if (mode === "enter" && folder) await enter(JSON.parse(readFileSync(file, "utf8")), folder);
else throw new Error("usage: enter.mjs show | offer | enter <listing.json> <folder>");
