// Store API clients for src/purchases.js, created on first use so other
// functions don't load them. Configuration: docs/premium-setup.md.
import { APIException, AppStoreServerAPIClient, Environment } from '@apple/app-store-server-library';
import { androidpublisher, auth } from '@googleapis/androidpublisher';

// App Store Server API errors that mean "not in this environment".
const NOT_HERE = new Set([4040010, 4040005, 4000006]);

/** Asks production first, then sandbox (TestFlight and Xcode testers). */
export function appleClient({ privateKey, keyId, issuerId, bundleId }) {
  if (!privateKey || !keyId || !issuerId) {
    throw new Error('App Store Server API is not configured (see docs/premium-setup.md).');
  }
  const prod = new AppStoreServerAPIClient(privateKey, keyId, issuerId, bundleId, Environment.PRODUCTION);
  const sandbox = new AppStoreServerAPIClient(privateKey, keyId, issuerId, bundleId, Environment.SANDBOX);
  return {
    async getAllSubscriptionStatuses(transactionId) {
      try {
        return await prod.getAllSubscriptionStatuses(transactionId);
      } catch (e) {
        if (!(e instanceof APIException) || !(NOT_HERE.has(e.apiError) || e.httpStatusCode === 404)) throw e;
      }
      try {
        return await sandbox.getAllSubscriptionStatuses(transactionId);
      } catch (e) {
        if (e instanceof APIException && (NOT_HERE.has(e.apiError) || e.httpStatusCode === 404)) return null;
        throw e;
      }
    },
  };
}

/**
 * Uses the function's own service account; give it access in Play Console
 * (Users and permissions → invite the service account → "View financial
 * data, orders and cancellation survey responses").
 */
export function playClient({ packageName }) {
  if (!packageName) throw new Error('ANDROID_PACKAGE is not set (see docs/premium-setup.md).');
  const api = androidpublisher({
    version: 'v3',
    auth: new auth.GoogleAuth({ scopes: ['https://www.googleapis.com/auth/androidpublisher'] }),
  });
  return {
    async getSubscription(token) {
      try {
        const res = await api.purchases.subscriptionsv2.get({ packageName, token });
        return res.data;
      } catch (e) {
        // Unknown or expired-long-ago tokens: no subscription.
        if ([400, 404, 410].includes(e?.code ?? e?.status)) return null;
        throw e;
      }
    },
  };
}
