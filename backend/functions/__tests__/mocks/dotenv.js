"use strict";

/**
 * dotenv mock — a no-op config() so the real backend/functions/.env is never
 * read into the test process (money-path constraint: tests must not depend on
 * or expose real credentials). Deterministic env vars come from
 * __tests__/helpers/setupEnv.js instead.
 */
module.exports = {
  config: () => ({ parsed: {} }),
};
