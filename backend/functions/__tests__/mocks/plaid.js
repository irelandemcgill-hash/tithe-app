"use strict";

/**
 * plaid mock — index.js constructs Configuration + PlaidApi at module load.
 * Method mocks are module-level singletons shared by every PlaidApi instance
 * so tests can assert "Plaid was never called" on the money path
 * (`require("plaid").__plaidApiMocks`).
 */
const __plaidApiMocks = {
  linkTokenCreate: jest.fn(async () => ({ data: { link_token: "mock-link-token" } })),
  itemPublicTokenExchange: jest.fn(async () => ({
    data: { access_token: "mock-access-token", item_id: "mock-item-id" },
  })),
  accountsBalanceGet: jest.fn(async () => ({ data: { accounts: [] } })),
  accountsGet: jest.fn(async () => ({ data: { accounts: [] } })),
  identityGet: jest.fn(async () => ({ data: { accounts: [] } })),
  // Retained only so "Plaid Identity is never called" is an assertion about a
  // real method rather than about an undefined one (verifyAccountOwnership.test.js).
  identityMatch: jest.fn(async () => ({ data: { accounts: [] } })),
  processorTokenCreate: jest.fn(async () => ({ data: { processor_token: "mock-processor-token" } })),
  itemRemove: jest.fn(async () => ({ data: {} })),
  sandboxPublicTokenCreate: jest.fn(async () => ({ data: { public_token: "mock-public-token" } })),
  webhookVerificationKeyGet: jest.fn(async () => ({ data: { key: null } })),
  transactionsSync: jest.fn(async () => ({
    data: { added: [], modified: [], removed: [], next_cursor: "cursor-0", has_more: false },
  })),
  transactionsRefresh: jest.fn(async () => ({ data: { request_id: "mock-refresh" } })),
  itemGet: jest.fn(async () => ({ data: { item: { consented_products: [] } } })),
};

class Configuration {
  constructor(config) {
    this.__config = config;
  }
}

class PlaidApi {
  constructor(configuration) {
    this.__configuration = configuration;
    Object.assign(this, __plaidApiMocks);
  }
}

const PlaidEnvironments = {
  production: "https://production.plaid.com",
  development: "https://development.plaid.com",
  sandbox: "https://sandbox.plaid.com",
};

module.exports = { Configuration, PlaidApi, PlaidEnvironments, __plaidApiMocks };
