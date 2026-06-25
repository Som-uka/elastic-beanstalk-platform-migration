# Migration Runbook

The repeatable procedure applied to every environment. Lowest-risk environments first; production last and one application at a time.

## Per-environment procedure
1. **Capture config.** Save the current environment's configuration so the clone starts from a known baseline.
2. **Create green.** Clone onto the new platform. Set security groups, health check path/matcher, and instance profile EXPLICITLY (see the critical lesson below).
3. **Validate green.** Poll until Ready + Green. Smoke-test via the green environment's own URL while it carries no production traffic.
4. **Swap.** Swap CNAMEs. Traffic moves to green instantly.
5. **Monitor.** Watch green health closely after the swap.
6. **Retain, then terminate blue.** Production: 14 days. Dev/test: 1 hour. Only terminate after the retention window passes clean.

## Critical lesson
> Elastic Beanstalk stores security groups in the launch configuration by NAME, not ID, and cloning to a new platform copies only explicitly-overridden settings, not platform defaults.

Consequence: anything relying on a platform default on the source environment can silently differ on the clone. Set security groups, health check configuration, and instance profile explicitly on every green environment. Do not assume they carried over.

## Rollback
At any point before blue termination, swap CNAMEs back. This is the entire reason for Blue/Green and for the long production retention window.
