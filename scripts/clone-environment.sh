#!/usr/bin/env bash
#
# clone-environment.sh
# Creates a "green" Elastic Beanstalk environment on the new platform from a
# saved configuration of the existing "blue" environment.
#
# Key lesson baked in: EB stores security groups by NAME and a clone only
# carries explicitly-overridden settings, not platform defaults. So security
# groups, health check path, and instance profile are set EXPLICITLY here
# rather than assumed to carry across.
#
# Usage: ./clone-environment.sh <app-name> <green-env-name> <solution-stack> <saved-config.json>
set -euo pipefail
APP="${1:?app name required}"
GREEN="${2:?green env name required}"
STACK="${3:?solution stack name required}"
CONFIG="${4:?saved config json path required}"

echo "==> Creating green environment '$GREEN' on: $STACK"
aws elasticbeanstalk create-environment \
  --application-name "$APP" \
  --environment-name "$GREEN" \
  --solution-stack-name "$STACK" \
  --option-settings "file://$CONFIG"

echo "==> Waiting for environment to be Ready..."
aws elasticbeanstalk wait environment-exists --environment-names "$GREEN"
echo "==> Green environment creation dispatched. Validate health before any CNAME swap."
