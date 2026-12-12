// Pass fixture for 8fa-sec-08-no-hardcoded-secrets-ts. Secrets must be read
// from the typed env loader; literals like `process.env.X` referenced via the
// `env` object never trigger the rule because the assigned value is not a
// string literal of length >= 16.
import { env } from '../../../../../../src/server/config/env';

export function getStripeConfig() {
  return {
    apiKey: env.STRIPE_SECRET_KEY,
    webhookSecret: env.STRIPE_WEBHOOK_SECRET,
  };
}
