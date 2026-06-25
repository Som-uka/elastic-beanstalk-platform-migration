# CR: Dev and Test Environment Migration

| Field | Details |
|---|---|
| Change ID | CR-EB-002 |
| Environment | Dev + Test |
| Risk Level | Low |
| Status | Complete |

## Description
Migrated all non-production environments to the new platform via Blue/Green. Non-prod blue environments used a short (1-hour) retention window since rollback urgency is low.

## Issues Encountered & Resolved
- **Missing default subnet in one AZ** caused Auto Scaling launch failures. Fixed by explicitly specifying subnets in the environment config rather than relying on defaults.
- **Health check mismatch** on cloned envs (path and matcher codes differed between platform defaults). Fixed by setting HealthCheckPath and MatcherHTTPCode explicitly.

## Post-Change Validation
- All dev/test environments Ready + Green on the new platform
- Health checks passing with explicit settings

## Rollback Plan
Swap back to blue within the retention window.

## Outcome
Success. All non-prod environments migrated; lessons fed forward to production.
