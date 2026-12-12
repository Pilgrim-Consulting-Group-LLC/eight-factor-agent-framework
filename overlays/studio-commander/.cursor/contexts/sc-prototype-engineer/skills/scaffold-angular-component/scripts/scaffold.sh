#!/usr/bin/env bash
# scaffold.sh — Generate an Angular standalone component skeleton
# Usage: bash scaffold.sh <component-name> <path> <type>
# Example: bash scaffold.sh win-card features/dashboard/components smart
#          bash scaffold.sh badge-pill shared/components dumb
#
# <type>: smart | dumb

set -euo pipefail

NAME=${1:?Component name required (e.g. win-card)}
PATH_REL=${2:?Relative path required (e.g. features/dashboard/components)}
TYPE=${3:-dumb}

# Derive PascalCase class name
CLASS=$(echo "$NAME" | sed 's/-\([a-z]\)/\U\1/g;s/^\([a-z]\)/\U\1/')
SELECTOR="sc-${NAME}"
TARGET="src/app/${PATH_REL}/${NAME}"

mkdir -p "$TARGET"

# ── Component class ──────────────────────────────────────────────────────────

if [ "$TYPE" = "smart" ]; then
cat > "${TARGET}/${NAME}.component.ts" << EOF
import { Component, inject, ChangeDetectionStrategy } from '@angular/core';
import { AsyncPipe } from '@angular/common';
import { Observable, startWith, catchError, map, of } from 'rxjs';
import { LoadingSkeletonComponent } from '../../../shared/components/loading-skeleton/loading-skeleton.component';
import { ErrorStateComponent }      from '../../../shared/components/error-state/error-state.component';

type ViewState = { state: 'loading' } | { state: 'loaded'; data: unknown } | { state: 'error' };

@Component({
  selector: '${SELECTOR}',
  standalone: true,
  imports: [AsyncPipe, LoadingSkeletonComponent, ErrorStateComponent],
  templateUrl: './${NAME}.component.html',
  styleUrl: './${NAME}.component.scss',
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class ${CLASS}Component {
  // TODO: inject the appropriate service token
  // private readonly service = inject(XXX_SERVICE);

  // readonly vm$: Observable<ViewState> = this.service.getData().pipe(
  //   map(data  => ({ state: 'loaded' as const, data })),
  //   startWith(  { state: 'loading' as const }),
  //   catchError(() => of({ state: 'error' as const }))
  // );
}
EOF
else
cat > "${TARGET}/${NAME}.component.ts" << EOF
import { Component, Input, Output, EventEmitter, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';

@Component({
  selector: '${SELECTOR}',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './${NAME}.component.html',
  styleUrl: './${NAME}.component.scss',
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class ${CLASS}Component {
  // TODO: replace with proper typed @Input from core/models/
  @Input({ required: true }) data!: unknown;
}
EOF
fi

# ── Template ─────────────────────────────────────────────────────────────────

if [ "$TYPE" = "smart" ]; then
cat > "${TARGET}/${NAME}.component.html" << EOF
<!-- TODO: uncomment when vm$ is wired
@if (vm\$ | async; as vm) {
  @switch (vm.state) {
    @case ('loading') { <sc-loading-skeleton /> }
    @case ('error')   { <sc-error-state />   }
    @case ('loaded')  { <!-- render here --> }
  }
}
-->
<p>${NAME} smart component placeholder</p>
EOF
else
cat > "${TARGET}/${NAME}.component.html" << EOF
<div class="${NAME}">
  <!-- TODO: render @Input() data -->
  <p>{{ data | json }}</p>
</div>
EOF
fi

# ── SCSS ─────────────────────────────────────────────────────────────────────

cat > "${TARGET}/${NAME}.component.scss" << EOF
:host {
  display: block;
}

.${NAME} {
  padding: var(--space-5);
  border-radius: var(--radius-card);
  background: var(--card-bg);
}
EOF

echo "✅  Scaffolded ${TYPE} component: ${TARGET}/"
echo "    Selector:   ${SELECTOR}"
echo "    Class:      ${CLASS}Component"
echo ""
echo "Next steps:"
echo "  1. Replace 'unknown' with the correct model type from core/models/"
echo "  2. Fill in the template"
echo "  3. Run: npm run lint:security"
