#!/usr/bin/env node
// Turns the nuvio.env.js shipped inside an official Nuvio TV package (.wgt or
// .ipk) into a local.properties file, so a patched build keeps the same
// backend, login, TMDB and Trakt configuration as the official release.
//
// The .wgt carries the file as written by upstream's buildRuntimeEnvScript();
// the webOS packager minifies it. Both only assign globalThis.__NUVIO_ENV__,
// so the script is run in an empty sandbox (no require, no process, no
// network) and the resulting object is read back.
//
// Usage: node env-from-official-wgt.mjs <nuvio.env.js> <local.properties>
import { readFileSync, writeFileSync } from "node:fs";
import vm from "node:vm";

const [source, target] = process.argv.slice(2);
if (!source || !target) {
  console.error("Usage: env-from-official-wgt.mjs <nuvio.env.js> <local.properties>");
  process.exit(2);
}

export function readNuvioEnv(scriptText) {
  const sandbox = Object.create(null);
  sandbox.globalThis = sandbox;
  sandbox.window = sandbox;
  vm.runInNewContext(String(scriptText), sandbox, { timeout: 1000 });
  const env = sandbox.__NUVIO_ENV__;
  if (!env || typeof env !== "object") {
    throw new Error("the script did not define __NUVIO_ENV__");
  }
  return env;
}

let values;
try {
  values = readNuvioEnv(readFileSync(source, "utf8"));
} catch (error) {
  console.error(`Could not read runtime settings from ${source}: ${error.message}`);
  process.exit(1);
}

const lines = Object.entries(values)
  .filter(([key]) => /^[A-Z0-9_]+$/.test(key))
  .map(([key, value]) => `${key}=${String(value ?? "").replace(/[\r\n]/g, "")}`);
writeFileSync(target, `${lines.join("\n")}\n`, "utf8");
console.log(`Wrote ${lines.length} runtime settings to ${target}`);
