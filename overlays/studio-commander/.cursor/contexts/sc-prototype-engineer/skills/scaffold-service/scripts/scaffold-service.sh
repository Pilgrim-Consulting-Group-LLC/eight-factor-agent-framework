#!/usr/bin/env bash
# scaffold-service.sh — Generate the interface + token + stub service trio
# Usage: bash scaffold-service.sh <domain-name>
# Example: bash scaffold-service.sh pipeline
#          → creates InjectionToken PIPELINE_SERVICE
#          → creates IPipelineService interface
#          → creates PipelineStubService

set -euo pipefail

DOMAIN=${1:?Domain name required (e.g. pipeline, media-vault)}

# Derive names
PASCAL=$(echo "$DOMAIN" | sed 's/-\([a-z]\)/\U\1/g;s/^\([a-z]\)/\U\1/')
CONST=$(echo "$DOMAIN" | tr '[:lower:]-' '[:upper:]_')
TOKEN="${CONST}_SERVICE"
IFACE="I${PASCAL}Service"
STUB="${PASCAL}StubService"
MODEL_FILE="src/app/core/models/${DOMAIN}.model.ts"
SERVICE_FILE="src/app/core/services/${DOMAIN}-stub.service.ts"

echo "Scaffolding service trio for domain: ${DOMAIN}"
echo "  Interface:  ${IFACE}"
echo "  Token:      ${TOKEN}"
echo "  Stub class: ${STUB}"
echo ""

# ── Model / Interface ────────────────────────────────────────────────────────

if [ -f "$MODEL_FILE" ]; then
  echo "⚠️  ${MODEL_FILE} already exists — skipping model creation."
else
cat > "$MODEL_FILE" << EOF
import { Observable } from 'rxjs';

// TODO: replace with actual API response shape
export interface ${PASCAL}Data {
  id: string;
}

export interface ${IFACE} {
  getData(): Observable<${PASCAL}Data>;
}
EOF
echo "✅  Created: ${MODEL_FILE}"
fi

# ── Stub Service ─────────────────────────────────────────────────────────────

if [ -f "$SERVICE_FILE" ]; then
  echo "⚠️  ${SERVICE_FILE} already exists — skipping service creation."
else
cat > "$SERVICE_FILE" << EOF
import { Injectable, inject } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { ${IFACE}, ${PASCAL}Data } from '../models/${DOMAIN}.model';
import { environment } from '../../../environments/environment';

@Injectable()
export class ${STUB} implements ${IFACE} {
  private readonly http = inject(HttpClient);
  private readonly base = environment.apiBase;

  getData(): Observable<${PASCAL}Data> {
    return this.http.get<${PASCAL}Data>(\`\${this.base}/${DOMAIN}\`);
  }
}
EOF
echo "✅  Created: ${SERVICE_FILE}"
fi

# ── InjectionToken reminder ───────────────────────────────────────────────────

echo ""
echo "📋  Manual step — add this to src/app/core/tokens/service.tokens.ts:"
echo ""
echo "  import { ${IFACE} } from '../models/${DOMAIN}.model';"
echo "  export const ${TOKEN} = new InjectionToken<${IFACE}>('${IFACE}');"
echo ""
echo "📋  Manual step — add this to src/app/app.config.ts providers:"
echo ""
echo "  import { ${TOKEN} } from './core/tokens/service.tokens';"
echo "  import { ${STUB} } from './core/services/${DOMAIN}-stub.service';"
echo "  { provide: ${TOKEN}, useClass: ${STUB} },"
echo ""
echo "📋  Manual step — create stub data file:"
echo "  stub-api/data/${DOMAIN}.json"
echo ""
echo "📋  Manual step — add route to stub-api/server.js:"
echo "  app.get('/api/${DOMAIN}', (_req, res) => res.json(readData('${DOMAIN}.json')));"
