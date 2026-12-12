// Fail fixture for 8fa-sec-08-no-hardcoded-secrets-ts. Frontend should never
// embed a real secret — and if Semgrep finds one, the rule fires.
const apiKey = 'sk_live_SEMGREP_FAIL_FIXTURE_NOT_REAL';
const webhookSecret = 'whsec_SEMGREP_FAIL_FIXTURE_NOT_REAL';
const stripeKey = 'pk_live_SEMGREP_FAIL_FIXTURE_NOT_REAL';

export function getAdminConfig() {
  return { apiKey, webhookSecret, stripeKey };
}
