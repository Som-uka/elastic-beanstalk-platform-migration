#!/usr/bin/env bash
#
# validate-green-health.sh
# Polls a green environment until it reports Ready + Green, then prints its
# direct URL so it can be smoke-tested BEFORE any traffic swap.
#
# Usage: ./validate-green-health.sh <green-env-name>
set -euo pipefail
GREEN="${1:?green env name required}"

for i in $(seq 1 30); do
  read -r STATUS HEALTH URL < <(aws elasticbeanstalk describe-environments \
    --environment-names "$GREEN" \
    --query 'Environments[0].[Status,Health,CNAME]' --output text)
  echo "[$i] Status=$STATUS Health=$HEALTH"
  if [[ "$STATUS" == "Ready" && "$HEALTH" == "Green" ]]; then
    echo "==> Healthy. Smoke-test directly before swap: http://$URL"
    exit 0
  fi
  sleep 20
done

echo "==> Did not reach Ready+Green in the polling window. Investigate before proceeding." >&2
exit 1
