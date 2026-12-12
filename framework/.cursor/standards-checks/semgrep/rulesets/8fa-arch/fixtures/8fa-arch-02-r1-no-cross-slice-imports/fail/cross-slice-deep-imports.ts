// FAIL: importing from another slice's service.ts — cross-slice deep import
import { AgencyService } from '../agency/service';

// FAIL: importing from another slice's router.ts — cross-slice deep import
import { agencyRouter } from '../vendor/router';

// FAIL: importing from another slice's repository
import { agencyRepo } from '../agency/agency.repo';
