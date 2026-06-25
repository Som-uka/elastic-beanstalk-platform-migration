# CR: Pilot Environment Migration

| Field | Details |
|---|---|
| Change ID | CR-EB-001 |
| Environment | Test (pilot) |
| Risk Level | Low |
| Status | Complete |

## Description
Proved the Blue/Green clone-and-swap process end to end on a single test environment before touching anything higher. Validated that a cloned environment on the new platform comes up healthy and serves traffic correctly after a CNAME swap.

## Steps Performed
1. Saved configuration from the existing environment
2. Created green environment on the new platform (scripts/clone-environment.sh)
3. Validated green health + smoke-tested via its direct URL
4. Swapped CNAMEs; confirmed serving; retained blue briefly then terminated

## Post-Change Validation
- Green reached Ready + Green
- Application responded correctly on the swapped URL

## Rollback Plan
Swap CNAMEs back to blue (still running during the pilot window).

## Outcome
Success. Process validated; cleared to proceed to dev/test at scale.
