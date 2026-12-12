// FAIL: direct process.env access bypasses the typed config loader
export function getApiKey(): string {
  return process.env.SHOPIFY_API_KEY ?? '';
}

export function getWebhookSecret(): string {
  const secret = process.env.SHOPIFY_WEBHOOK_SECRET;
  return secret || 'default';
}
