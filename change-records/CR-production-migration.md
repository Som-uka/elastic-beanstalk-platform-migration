# CR: Production Environment Migration

| Field | Details |
|---|---|
| Change ID | CR-EB-003 |
| Environment | Production |
| Risk Level | Medium |
| Status | Complete |

## Description
Migrated production environments to the new platform one application at a time via Blue/Green, each with a 14-day blue retention window so a swap-back remains possible days after cutover if a latent issue surfaces.

## Issue Encountered & Resolved
- **Shared security group blocked blue termination.** An SG auto-created for one environment had been manually attached to unrelated production instances, so the original blue could not be cleanly terminated. Fixed by auditing SG attachments, consolidating each instance onto its own dedicated SG, then terminating.

## Steps Performed
1. Clone to green on new platform (explicit SGs, health check, instance profile)
2. Validate + smoke-test green directly
3. Swap CNAMEs (scripts/swap-and-monitor.sh)
4. Monitor; retain blue 14 days; terminate on schedule

## Post-Change Validation
- Each production app served correctly post-swap
- 14-day retention honoured before blue termination

## Rollback Plan
Swap CNAMEs back to the retained blue environment (available for 14 days).

## Outcome
Success. Production estate migrated ahead of the platform end-of-support deadline, zero downtime.
