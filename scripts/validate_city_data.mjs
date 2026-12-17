#!/usr/bin/env node

import fs from "node:fs";
import path from "node:path";
import {fileURLToPath} from "node:url";

const modularCityRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const cityDataDir = process.env.MODULAR_CITY_DATA_DIR
  ? path.resolve(process.env.MODULAR_CITY_DATA_DIR)
  : path.join(modularCityRoot, "_data", "city");
const requiredFiles = ["civic.json", "departments.json", "services.json"];
const parsed = new Map();
const errors = [];

const cityDataFiles = fs.existsSync(cityDataDir)
  ? fs.readdirSync(cityDataDir).filter((filename) => filename.endsWith(".json")).sort()
  : [];

for (const filename of cityDataFiles) {
  const filePath = path.join(cityDataDir, filename);
  try {
    parsed.set(filename, JSON.parse(fs.readFileSync(filePath, "utf8")));
  } catch (error) {
    errors.push(`${filename}: invalid JSON (${error.message})`);
  }
}

for (const filename of requiredFiles) {
  if (!parsed.has(filename) && !cityDataFiles.includes(filename)) {
    errors.push(`${filename}: missing; run bin/setup`);
  }
}

const civic = parsed.get("civic.json");
if (civic && (!civic.jurisdiction || !Array.isArray(civic.services))) {
  errors.push("civic.json: expected jurisdiction and services");
}

const departments = parsed.get("departments.json");
if (departments && !Array.isArray(departments)) {
  errors.push("departments.json: expected an array");
}

const services = parsed.get("services.json");
if (services && !Array.isArray(services)) {
  errors.push("services.json: expected an array");
}

if (Array.isArray(services)) {
  const ids = new Set();
  const slugs = new Set();
  const civicServiceIds = new Set(
    Array.isArray(civic?.services) ? civic.services.map((service) => service.id) : []
  );

  services.forEach((service, index) => {
    const location = `services.json[${index}]`;
    for (const field of ["id", "civic_data_id", "slug", "name"]) {
      if (typeof service[field] !== "string" || service[field].trim() === "") {
        errors.push(`${location}.${field}: expected a non-empty string`);
      }
    }
    if (ids.has(service.id)) errors.push(`${location}.id: duplicate ${service.id}`);
    if (slugs.has(service.slug)) errors.push(`${location}.slug: duplicate ${service.slug}`);
    if (service.id) ids.add(service.id);
    if (service.slug) slugs.add(service.slug);
    if (service.civic_data_id && !civicServiceIds.has(service.civic_data_id)) {
      errors.push(`${location}.civic_data_id: no matching service in civic.json`);
    }
  });
}

// Touchpoints ids attach to service and department records (see TOUCHPOINTS_FORM_SPEC.md).
// An id is null until Touchpoints assigns one; otherwise it must be a UUID.
const uuidPattern = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const feedbackKinds = new Set(["service", "park"]);
const requestTypes = parsed.get("request_types.json");
const open311Codes = new Set(
  Array.isArray(requestTypes) ? requestTypes.map((requestType) => requestType.service_code) : []
);

function checkOptionalUuid(value, location) {
  if (value !== null && value !== undefined && !(typeof value === "string" && uuidPattern.test(value))) {
    errors.push(`${location}: expected a UUID or null`);
  }
}

function checkTouchpoints(touchpoints, location) {
  if (touchpoints === undefined) return;
  if (touchpoints === null || typeof touchpoints !== "object") {
    errors.push(`${location}: expected an object`);
    return;
  }
  const form = touchpoints.feedback_form;
  if (form !== undefined) {
    if (!form || !feedbackKinds.has(form.kind)) {
      errors.push(`${location}.feedback_form.kind: expected "service" or "park"`);
    }
    checkOptionalUuid(form?.id, `${location}.feedback_form.id`);
  }
  const request = touchpoints.request;
  if (request !== undefined) {
    if (!request || typeof request.process !== "string" || request.process.trim() === "") {
      errors.push(`${location}.request.process: expected a non-empty string`);
    }
    checkOptionalUuid(request?.intake_form_id, `${location}.request.intake_form_id`);
    if (request?.open311_service_code !== undefined && !open311Codes.has(request.open311_service_code)) {
      errors.push(`${location}.request.open311_service_code: no matching request type in request_types.json`);
    }
    if (
      request?.response_deadline_business_days !== undefined &&
      !(Number.isInteger(request.response_deadline_business_days) && request.response_deadline_business_days > 0)
    ) {
      errors.push(`${location}.request.response_deadline_business_days: expected a positive integer`);
    }
    // A Touchpoints path-story share link: one annotated example path through the process.
    if (
      request?.process_story_url !== null &&
      request?.process_story_url !== undefined &&
      !/^https:\/\/[^/]+\/process-models\/[^/]+\/stories\/[^/?#]+$/.test(request.process_story_url)
    ) {
      errors.push(`${location}.request.process_story_url: expected https://<host>/process-models/<id>/stories/<token> or null`);
    }
  }
}

if (Array.isArray(services)) {
  services.forEach((service, index) => checkTouchpoints(service.touchpoints, `services.json[${index}].touchpoints`));
}
if (Array.isArray(departments)) {
  departments.forEach((department, index) => {
    checkTouchpoints(department.touchpoints, `departments.json[${index}].touchpoints`);
    if (
      department.facilities !== undefined &&
      !(Array.isArray(department.facilities) && department.facilities.every((name) => typeof name === "string" && name.trim() !== ""))
    ) {
      errors.push(`departments.json[${index}].facilities: expected an array of non-empty strings`);
    }
  });
}

// Every service and official belongs to an agency on file, and every department is one.
if (civic && Array.isArray(civic.agencies)) {
  const agencyIds = new Set(civic.agencies.map((agency) => agency.id));
  for (const kind of ["services", "officials"]) {
    (Array.isArray(civic[kind]) ? civic[kind] : []).forEach((record, index) => {
      if (!agencyIds.has(record.agency_id)) {
        errors.push(`civic.json ${kind}[${index}].agency_id: no agency ${record.agency_id}`);
      }
    });
  }
  (Array.isArray(departments) ? departments : []).forEach((department, index) => {
    if (!agencyIds.has(department.id)) {
      errors.push(`departments.json[${index}].id: no agency ${department.id} in civic.json`);
    }
  });
}

// A city generated from the template carries none of the example city's names, ids or codes.
// Files about the product itself may name it.
const exampleCityId = "modular-city";
const productFiles = new Set(["stack_comparison.json", "ui_components.json"]);
const exampleCityMarks = [/modular[ -]city/i, /modularcity\.org/i, /\bMC311-/, /\bMC-MTG-/];
if (civic?.jurisdiction?.id && civic.jurisdiction.id !== exampleCityId) {
  for (const filename of cityDataFiles) {
    if (productFiles.has(filename)) continue;
    const text = fs.readFileSync(path.join(cityDataDir, filename), "utf8");
    for (const mark of exampleCityMarks) {
      const found = text.match(mark);
      if (found) errors.push(`${filename}: names the example city ("${found[0]}")`);
    }
  }
}

// A sample city's phone numbers stay in the range reserved for fiction: 555-0100 to 555-0199.
if (civic?.jurisdiction?.sample === true) {
  const anyPhone = /\(?\b\d{3}\)?[ .-]\d{3}[ .-]\d{4}\b/g;
  const fictionalPhone = /^\(555\) 555-01\d\d$/;
  for (const filename of cityDataFiles) {
    if (productFiles.has(filename)) continue;
    const text = fs.readFileSync(path.join(cityDataDir, filename), "utf8");
    for (const phone of new Set(text.match(anyPhone) ?? [])) {
      if (!fictionalPhone.test(phone)) {
        errors.push(`${filename}: phone ${phone} is outside (555) 555-0100 to (555) 555-0199`);
      }
    }
  }
}

if (errors.length > 0) {
  console.error("City data validation failed:");
  for (const error of errors) console.error(`- ${error}`);
  process.exit(1);
}

console.log(
  `Validated ${cityDataFiles.length} city data files in ${path.relative(modularCityRoot, cityDataDir)}.`
);
