/**
 * Direct Plaid + Dwolla SANDBOX money-path verification.
 *
 * Replicates the exact SDK calls the Cloud Functions make
 * (processorTokenCreate -> Dwolla funding source -> transfer -> status), with
 * full token control and ZERO mock fallbacks. Any step the deployed functions
 * would have silently masked with a `mock-` token fails HARD here.
 *
 * This answers the open question: does the real Plaid -> Dwolla money rail
 * actually work in sandbox, or have the mock fallbacks been hiding a break?
 *
 * No real money moves (Dwolla sandbox). No Firebase needed.
 *
 * Usage: cd backend/functions && node e2e-money-path.js
 */
require("dotenv").config();
const { Configuration, PlaidApi, PlaidEnvironments } = require("plaid");
const Client = require("dwolla-v2").Client;

const PLAID_ENV = process.env.PLAID_ENV || "sandbox";
const DWOLLA_ENV = process.env.DWOLLA_ENV || "sandbox";

const plaid = new PlaidApi(
  new Configuration({
    basePath: PlaidEnvironments[PLAID_ENV],
    baseOptions: {
      headers: {
        "PLAID-CLIENT-ID": process.env.PLAID_CLIENT_ID,
        "PLAID-SECRET": process.env.PLAID_SECRET,
      },
    },
  })
);

const dwolla = new Client({
  key: process.env.DWOLLA_KEY,
  secret: process.env.DWOLLA_SECRET,
  environment: DWOLLA_ENV === "production" ? "production" : "sandbox",
});

const SANDBOX_INSTITUTION = "ins_109508"; // First Platypus Bank — supports auth + multiple accounts

let pass = 0, fail = 0;
function ok(step, detail) { console.log(`  ✅ ${step}${detail ? " — " + detail : ""}`); pass++; }
function bad(step, detail) { console.log(`  ❌ ${step}${detail ? " — " + detail : ""}`); fail++; }
function dwollaErr(e) {
  const embedded = e?.body?._embedded?.errors;
  if (embedded) return embedded.map((x) => `${x.code}: ${x.message}${x.path ? " (" + x.path + ")" : ""}`).join("; ");
  return e?.body?.message || e?.message || String(e);
}

async function makeFundingSource(label, accountIdGetter) {
  // Each funding source = its own Plaid item (public token -> exchange -> accounts)
  // -> processor token (processor: dwolla) -> Dwolla funding source.
  const ptResp = await plaid.sandboxPublicTokenCreate({
    institution_id: SANDBOX_INSTITUTION,
    initial_products: ["auth"],
  });
  const publicToken = ptResp.data.public_token;

  const exResp = await plaid.itemPublicTokenExchange({ public_token: publicToken });
  const accessToken = exResp.data.access_token;

  const accResp = await plaid.accountsGet({ access_token: accessToken });
  const accounts = accResp.data.accounts || [];
  const account = accountIdGetter(accounts);
  if (!account) throw new Error(`no suitable account for ${label} (got ${accounts.map(a => a.subtype).join(",")})`);

  // THE critical real call the function mocks on failure (index.js:493-509)
  const procResp = await plaid.processorTokenCreate({
    access_token: accessToken,
    account_id: account.account_id,
    processor: "dwolla",
  });
  const processorToken = procResp.data.processor_token;
  if (!processorToken || processorToken.startsWith("processor-sandbox-mock")) {
    throw new Error(`processor token looks mock/empty: ${processorToken}`);
  }
  ok(`${label}: real Plaid processor token`, `${account.subtype} acct, token ${processorToken.slice(0, 22)}…`);

  return { processorToken, accountName: `${label} (${account.subtype})` };
}

async function run() {
  console.log("╔══════════════════════════════════════════════════╗");
  console.log("║  Tithe money-path E2E — Plaid + Dwolla SANDBOX   ║");
  console.log("╚══════════════════════════════════════════════════╝");
  console.log(`PLAID_ENV=${PLAID_ENV}  DWOLLA_ENV=${DWOLLA_ENV}\n`);

  if (PLAID_ENV !== "sandbox" || DWOLLA_ENV !== "sandbox") {
    console.log("⚠️  Not both sandbox — refusing to run (no real money).");
    process.exit(2);
  }

  let sourceFS, destFS, customerUrl, sourceUrl, destUrl, transferUrl;

  // 1. Plaid: build two real processor tokens (source=checking, dest=savings)
  console.log("Step 1: Plaid sandbox → exchange → processor tokens (NO mocks)");
  try {
    sourceFS = await makeFundingSource("source", (a) => a.find((x) => x.subtype === "checking") || a[0]);
    destFS = await makeFundingSource("destination", (a) => a.find((x) => x.subtype === "savings") || a.find((x) => x.subtype === "checking") || a[0]);
  } catch (e) {
    bad("Plaid processor token path", e.message);
    console.log("\n→ The real Plaid path is broken; the functions would have masked this with a mock token.");
    return finish();
  }

  // 2. Dwolla: VERIFIED personal customer. Required for me-to-me ACH —
  //    unverified customers hit "Restricted: Account or customer restricted".
  //    Needs KYC (address, DOB, SSN last-4); sandbox auto-verifies valid data.
  console.log("\nStep 2: Dwolla sandbox VERIFIED personal customer");
  try {
    const email = `e2e-${Date.now()}@takeyourtithe.com`;
    const resp = await dwolla.post("customers", {
      firstName: "E2E", lastName: "Verify", email, type: "personal",
      address1: "99-99 33rd St", city: "Some City", state: "NY", postalCode: "11101",
      dateOfBirth: "1970-01-01", ssn: "1234",
    });
    customerUrl = resp.headers.get("Location");
    const cstatus = (await dwolla.get(customerUrl)).body.status;
    if (cstatus !== "verified") throw new Error(`customer status=${cstatus} (expected verified)`);
    ok("Dwolla verified customer", customerUrl.split("/").pop());
  } catch (e) {
    bad("Dwolla customer", dwollaErr(e));
    return finish();
  }

  // 3. Dwolla: funding sources from the REAL processor tokens (function mocks on failure: index.js:514-531)
  console.log("\nStep 3: Dwolla funding sources from real processor tokens");
  try {
    const r = await dwolla.post(`${customerUrl}/funding-sources`, { plaidToken: sourceFS.processorToken, name: sourceFS.accountName });
    sourceUrl = r.headers.get("Location");
    if (sourceUrl.includes("mock-")) throw new Error("got a mock funding source URL");
    ok("source funding source", sourceUrl.split("/").pop());
  } catch (e) {
    bad("source funding source", dwollaErr(e));
    return finish();
  }
  try {
    const r = await dwolla.post(`${customerUrl}/funding-sources`, { plaidToken: destFS.processorToken, name: destFS.accountName });
    destUrl = r.headers.get("Location");
    if (destUrl.includes("mock-")) throw new Error("got a mock funding source URL");
    ok("destination funding source", destUrl.split("/").pop());
  } catch (e) {
    bad("destination funding source", dwollaErr(e));
    return finish();
  }

  // 4. Dwolla: the actual consequence — me-to-me transfer (function mocks on failure: index.js:665-698)
  console.log("\nStep 4: Dwolla me-to-me transfer ($5.00) — the consequence mechanic");
  try {
    const r = await dwolla.post("transfers", {
      _links: { source: { href: sourceUrl }, destination: { href: destUrl } },
      amount: { currency: "USD", value: "5.00" },
      // metadata removed: Dwolla rejects it for unverified-customer me-to-me
      // transfers ("Metadata not supported for this type of transfer"). sessionId
      // is persisted in our own Firestore transfer record instead.
    }, { "Idempotency-Key": `e2e-${Date.now()}` });
    transferUrl = r.headers.get("Location");
    if (transferUrl.includes("mock-")) throw new Error("got a mock transfer URL");
    ok("transfer created", transferUrl.split("/").pop());
  } catch (e) {
    bad("transfer", dwollaErr(e));
    console.log("\n→ If this is a Dwolla business-rule error (e.g. customer/funding verification),");
    console.log("  it is a REAL production constraint the consequence mechanic must handle — not a mock issue.");
    return finish();
  }

  // 5. Dwolla: real transfer status (function fakes 'processed' on mock: index.js:778-791)
  console.log("\nStep 5: Dwolla transfer status (real read)");
  try {
    const r = await dwolla.get(transferUrl);
    ok("transfer status", r.body.status);
  } catch (e) {
    bad("transfer status", dwollaErr(e));
  }

  finish();
}

function finish() {
  console.log("\n╔══════════════════════════════════════════════════╗");
  console.log(`║  ${fail === 0 ? "REAL MONEY RAIL VERIFIED" : "MONEY RAIL HAS A REAL FAILURE"} — ${pass} ok / ${fail} fail`);
  console.log("╚══════════════════════════════════════════════════╝");
  if (fail === 0) {
    console.log("Plaid processor tokens, Dwolla funding sources, transfer, and status");
    console.log("all succeeded with REAL sandbox calls — no mock fallbacks triggered.");
  } else {
    console.log("A real call failed above. In the deployed functions this path would");
    console.log("fall back to a mock and look like success — that is the bug to fix.");
  }
  process.exit(fail > 0 ? 1 : 0);
}

run().catch((e) => { console.error("Fatal:", e.message); process.exit(1); });
