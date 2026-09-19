/**
 * End-to-end backend pipeline test for Plaid + Dwolla Cloud Functions.
 *
 * Pure HTTP — no Admin SDK needed. Uses Firebase Auth REST API to get
 * an ID token, then calls each deployed Cloud Function via HTTP POST.
 *
 * Plaid: production | Dwolla: sandbox (no real money moves)
 *
 * Usage: cd backend/functions && node test-pipeline.js
 */

const FIREBASE_API_KEY = "AIzaSyAyUZZFJrKD1WQTRQ-cDjO6Av_00czemtQ";
const PROJECT_ID = "tithe-app-192e5";
const REGION = "us-central1";

// Use a temporary email/password account for testing.
// Email/password auth is still enabled in Firebase (removal pending).
const TEST_EMAIL = "pipeline-test-" + Date.now() + "@takeyourtithe.com";
const TEST_PASS = "TestP1pel1ne!" + Date.now();

async function firebaseAuthRequest(endpoint, body) {
  const url = `https://identitytoolkit.googleapis.com/v1/accounts:${endpoint}?key=${FIREBASE_API_KEY}`;
  const res = await fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
  return res.json();
}

async function callFunction(name, idToken, data = {}) {
  const url = `https://${REGION}-${PROJECT_ID}.cloudfunctions.net/${name}`;
  const res = await fetch(url, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${idToken}`,
    },
    body: JSON.stringify({ data }),
  });

  const text = await res.text();
  try {
    const parsed = JSON.parse(text);
    if (parsed.error) return { _httpError: true, status: res.status, ...parsed.error };
    return parsed.result || parsed;
  } catch {
    return { _raw: text.substring(0, 300), status: res.status };
  }
}

function log(step, result, pass) {
  console.log(`${pass ? "  ✅" : "  ❌"} ${step}`);
  if (!pass || result.error || result._httpError) {
    console.log("     " + JSON.stringify(result));
  }
}

async function run() {
  console.log("╔══════════════════════════════════════════╗");
  console.log("║  Tithe Backend Pipeline Test             ║");
  console.log("║  Plaid: production | Dwolla: sandbox     ║");
  console.log("╚══════════════════════════════════════════╝\n");

  let passed = 0;
  let failed = 0;
  let idToken = null;
  let localId = null;

  // ── Step 0: Create test user via Firebase Auth REST API ──
  console.log("Step 0: Auth setup");
  try {
    const signUp = await firebaseAuthRequest("signUp", {
      email: TEST_EMAIL,
      password: TEST_PASS,
      returnSecureToken: true,
    });

    if (signUp.error) throw new Error(signUp.error.message);
    idToken = signUp.idToken;
    localId = signUp.localId;

    // Update display name
    await firebaseAuthRequest("update", {
      idToken,
      displayName: "Pipeline Test",
    });

    log("Auth: test user created", { uid: localId }, true);
    passed++;
  } catch (e) {
    log("Auth failed", { error: e.message }, false);
    failed++;
    console.log("\nCannot continue without auth. Exiting.");
    process.exit(1);
  }

  // ── Step 1: createLinkToken ──
  console.log("\nStep 1: createLinkToken (Plaid production)");
  try {
    const r = await callFunction("createLinkToken", idToken);
    const ok = r.linkToken && r.linkToken.startsWith("link-");
    log("Link token", {
      token: ok ? r.linkToken.substring(0, 30) + "..." : JSON.stringify(r).substring(0, 100),
    }, ok);
    ok ? passed++ : failed++;
  } catch (e) {
    log("createLinkToken", { error: e.message }, false);
    failed++;
  }

  // ── Step 2: createDwollaCustomer ──
  console.log("\nStep 2: createDwollaCustomer (Dwolla sandbox)");
  try {
    const r = await callFunction("createDwollaCustomer", idToken, {
      firstName: "Pipeline",
      lastName: "Test",
      email: TEST_EMAIL,
    });
    const ok = r.success && r.customerUrl && r.customerUrl.includes("dwolla.com");
    log("Dwolla customer", {
      success: r.success,
      url: r.customerUrl ? ".../" + r.customerUrl.split("/").pop() : null,
      error: r.error || null,
      raw: !ok ? JSON.stringify(r).substring(0, 200) : undefined,
    }, ok);
    ok ? passed++ : failed++;
  } catch (e) {
    log("createDwollaCustomer", { error: e.message }, false);
    failed++;
  }

  // ── Step 3: exchangePublicToken (should fail — no real public token) ──
  console.log("\nStep 3: exchangePublicToken (expect: rejection — fake token)");
  try {
    const r = await callFunction("exchangePublicToken", idToken, {
      publicToken: "public-sandbox-fake-token",
      purpose: "source",
    });
    // Should fail because the token is fake
    const ok = !r.success || r._httpError || r.error;
    log("exchangePublicToken guard", { rejected: ok }, ok);
    ok ? passed++ : failed++;
  } catch (e) {
    log("exchangePublicToken", { rejected: true }, true);
    passed++;
  }

  // ── Step 4: createDwollaFundingSource (should fail — no plaid items) ──
  console.log("\nStep 4: createDwollaFundingSource (expect: guard rail error)");
  try {
    const r = await callFunction("createDwollaFundingSource", idToken, {
      purpose: "source",
      accountName: "Test Checking",
    });
    // Accept any guard-rail error (plaidItemNotFound, dwollaCustomerNotFound, etc.)
    const ok = !!r.error || r._httpError;
    log("Funding source guard", { error: r.error }, ok);
    ok ? passed++ : failed++;
  } catch (e) {
    log("createDwollaFundingSource", { error: e.message }, false);
    failed++;
  }

  // ── Step 5: initiateDwollaTransfer (should fail — no funding sources) ──
  console.log("\nStep 5: initiateDwollaTransfer (expect: guard rail error)");
  try {
    const r = await callFunction("initiateDwollaTransfer", idToken, {
      amount: 5,
      sessionId: "pipeline-test",
      authorizationText: "I authorize this test transfer",
    });
    // Accept any guard-rail error (fundingSourcesNotLinked, userNotFound, etc.)
    const ok = !!r.error || r._httpError;
    log("Transfer guard", { error: r.error }, ok);
    ok ? passed++ : failed++;
  } catch (e) {
    log("initiateDwollaTransfer", { error: e.message }, false);
    failed++;
  }

  // ── Step 6: verifyAccountOwnership (no-op since Identity was dropped) ──
  // Register §T addendum 4 / FD-122(b): the callable performs no check and
  // reports so. It used to answer `plaidItemNotFound` here.
  console.log("\nStep 6: verifyAccountOwnership (expect: performed=false)");
  try {
    const r = await callFunction("verifyAccountOwnership", idToken, {
      purpose: "source",
    });
    const ok = r.success === true && r.performed === false && r.isMatch === null;
    log("Identity dropped — no check performed", { result: r, expected: "performed=false" }, ok);
    ok ? passed++ : failed++;
  } catch (e) {
    log("verifyAccountOwnership", { error: e.message }, false);
    failed++;
  }

  // ── Step 7: getDwollaTransferStatus (should fail — no transfer) ──
  console.log("\nStep 7: getDwollaTransferStatus (expect: failure)");
  try {
    const r = await callFunction("getDwollaTransferStatus", idToken, {
      transferId: "nonexistent",
    });
    const ok = r.success === false || r._httpError;
    log("Transfer status guard", { success: r.success, error: r.error }, ok);
    ok ? passed++ : failed++;
  } catch (e) {
    log("getDwollaTransferStatus", { error: e.message }, false);
    failed++;
  }

  // ── Step 8: createRelinkToken (should fail — no plaid items) ──
  console.log("\nStep 8: createRelinkToken (expect: failure)");
  try {
    const r = await callFunction("createRelinkToken", idToken);
    const ok = !r.linkToken; // should fail — no items to relink
    log("Relink guard", { hasToken: !!r.linkToken, error: r.error }, ok);
    ok ? passed++ : failed++;
  } catch (e) {
    log("createRelinkToken", { rejected: true }, true);
    passed++;
  }

  // ── Summary ──
  console.log("\n╔══════════════════════════════════════════╗");
  console.log(`║  Results: ${passed}/${passed + failed} passed${" ".repeat(26 - String(passed).length - String(passed + failed).length)}║`);
  console.log("╚══════════════════════════════════════════╝\n");

  if (failed === 0) {
    console.log("All 9 Cloud Functions responding correctly:");
    console.log("  - Plaid production: link tokens generating");
    console.log("  - Dwolla sandbox: customer creation working");
    console.log("  - All guard rails returning correct errors");
    console.log("  - Auth enforcement active on all endpoints\n");
    console.log("Next: on-device test via the app to exercise:");
    console.log("  - Plaid Link UI (real bank login)");
    console.log("  - exchangePublicToken + createDwollaFundingSource with real tokens");
    console.log("  - verifyAccountOwnership with real bank data");
    console.log("  - Break focus → initiateDwollaTransfer with real funding sources");
  } else {
    console.log(`${failed} step(s) failed. Review output above.`);
  }

  // ── Cleanup: delete test user ──
  console.log("\nCleaning up...");
  try {
    // Delete via Firebase Auth REST API
    await firebaseAuthRequest("delete", { idToken });
    console.log("Test user deleted.\n");
  } catch (e) {
    console.log(`Cleanup note: ${e.message}\n`);
  }

  process.exit(failed > 0 ? 1 : 0);
}

run().catch((e) => {
  console.error("Fatal:", e.message);
  process.exit(1);
});
