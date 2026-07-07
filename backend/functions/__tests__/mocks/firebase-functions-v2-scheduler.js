"use strict";

/**
 * firebase-functions/v2/scheduler mock — same inert-trigger shape as the
 * firestore trigger mock; index.js registers onSchedule jobs at module load.
 */
function onSchedule(optsOrHandler, maybeHandler) {
  const handler = typeof optsOrHandler === "function" ? optsOrHandler : maybeHandler;
  const opts = typeof optsOrHandler === "function" ? {} : optsOrHandler || {};
  const fn = (event) => handler(event);
  fn.run = (event) => handler(event);
  fn.__opts = opts;
  fn.__handler = handler;
  return fn;
}

module.exports = { onSchedule };
