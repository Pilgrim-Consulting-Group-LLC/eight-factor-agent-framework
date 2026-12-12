// PASS: reading env via the typed config loader
import { env } from '../../config/env';

export function getApiKey(): string {
  return env.SHOPIFY_API_KEY;
}
