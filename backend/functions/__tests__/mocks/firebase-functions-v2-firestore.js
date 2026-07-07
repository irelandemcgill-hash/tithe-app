"use strict";

/**
 * firebase-functions/v2/firestore mock — index.js registers Firestore
 * triggers at module load; these factories return inert function objects with
 * `.run(event)` so the module loads cleanly and triggers stay invocable if a
 * future test wants them.
 */
function makeTriggerFactory() {
  return function trigger(optsOrHandler, maybeHandler) {
    const handler = typeof optsOrHandler === "function" ? optsOrHandler : maybeHandler;
    const opts = typeof optsOrHandler === "function" ? {} : optsOrHandler || {};
    const fn = (event) => handler(event);
    fn.run = (event) => handler(event);
    fn.__opts = opts;
    fn.__handler = handler;
    return fn;
  };
}

module.exports = {
  onDocumentWritten: makeTriggerFactory(),
  onDocumentCreated: makeTriggerFactory(),
  onDocumentUpdated: makeTriggerFactory(),
  onDocumentDeleted: makeTriggerFactory(),
};
