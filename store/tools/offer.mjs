// Enters the lowest age, no price, all countries and no content of others.
import { APP, ask, change, get, infos, isDraft, prices } from "./apple.mjs";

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

// Apple's pages do not tell whether these want a yes or no, or how often.
const UNKNOWN = ["datingAndRelationships", "sharedLocation", "socialMedia", "socialMediaAgeRestricted"];

const enterAge = async () => {
  const info = (await infos()).find(isDraft);
  const { data: age } = await get(`/v1/appInfos/${info.id}/ageRatingDeclaration`);
  const asked = Object.keys(age.attributes);
  console.log("not answered here:", asked.filter((one) => ![...NO, ...NONE, ...UNKNOWN].includes(one)).join(", "));
  await change("ageRatingDeclarations", age.id, {
    ...Object.fromEntries(NO.filter((one) => asked.includes(one)).map((one) => [one, false])),
    ...Object.fromEntries(NONE.filter((one) => asked.includes(one)).map((one) => [one, "NONE"])),
  });
  for (const one of UNKNOWN.filter((name) => asked.includes(name))) {
    const answer = (value) => change("ageRatingDeclarations", age.id, { [one]: value });
    await answer(false)
      .catch(() => answer("NONE"))
      .catch((error) => console.log("left open:", one, error.message));
  }
};

const app = { data: { type: "apps", id: APP } };

const enterPrice = async () => {
  const there = await prices();
  if (there.length > 0) {
    console.log("a price is there already, so it stays:", there.join(", "));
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

const enterRights = () =>
  change("apps", APP, { contentRightsDeclaration: "DOES_NOT_USE_THIRD_PARTY_CONTENT" });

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

/** Enters who may use the app, what it costs and where it is offered. */
export const offer = async () => {
  await enterAge();
  await enterPrice();
  await enterCountries();
  await enterRights();
};
