# Lessons Learned

## 1. Cloning is not copying
The single most important lesson. EB clones carry only overridden settings, and store SGs by name. Treat every green environment as needing explicit configuration of security groups, health checks, and instance profile.

## 2. Don't trust default subnets
A missing default subnet in one availability zone caused Auto Scaling launch failures. Specify subnets explicitly rather than relying on account defaults that may be incomplete.

## 3. Audit security group attachments before terminating blue
A security group auto-created for one environment had been manually attached to unrelated production instances. That cross-attachment blocked clean termination of the old environment. Audit what is attached where before assuming you can tear something down.

## 4. Health checks fail quietly on clones
Cloned environments showed unhealthy because the health check path and expected HTTP matcher codes differed between old and new platform defaults. Set them explicitly and validate before swapping.

## 5. Long retention windows are cheap insurance
Keeping production blue environments for 14 days costs some money but means a latent issue discovered days later is a one-command swap-back, not an incident.

## 6. Approval discipline matters
Blue/Green only protects you if you don't pre-emptively destroy the fallback. Blue environments should never be terminated, and traffic-affecting settings never changed, without explicit sign-off.
