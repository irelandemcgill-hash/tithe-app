"use strict";

/**
 * dwolla-v2 mock.
 *
 * index.js constructs the Dwolla client ONCE at module load
 * (`new Client({...})`), so the mock exposes module-level jest.fn()s that
 * every Client instance shares — tests reach the exact same functions the
 * loaded index.js calls via `require("dwolla-v2").__postMock`.
 *
 * The real dwolla-v2 response exposes `headers.get("Location")` (a fetch
 * Headers object); `makeDwollaResponse` reproduces that contract with a Map.
 */
const postMock = jest.fn(async () => makeDwollaResponse(null));
const getMock = jest.fn(async () => ({ body: {} }));

class Client {
  constructor(config) {
    this.__config = config;
    this.post = postMock;
    this.get = getMock;
  }
}

function makeDwollaResponse(locationUrl) {
  return {
    status: 201,
    headers: new Map(locationUrl ? [["Location", locationUrl]] : []),
    body: {},
  };
}

module.exports = { Client, __postMock: postMock, __getMock: getMock, makeDwollaResponse };
