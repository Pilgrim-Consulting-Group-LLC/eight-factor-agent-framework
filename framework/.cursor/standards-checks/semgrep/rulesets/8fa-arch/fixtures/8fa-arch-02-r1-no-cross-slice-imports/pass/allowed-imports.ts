// PASS: importing from ports.ts is allowed
import { AgencyPort } from '../agency/ports';
import { VendorPort } from '../vendor/ports.ts';

// PASS: importing from within the same slice is allowed
import { helper } from './utils';
import { localType } from './types';

// PASS: importing from _core/ is allowed (not a slice)
import { LoggerPort } from '../../_core/logger';
