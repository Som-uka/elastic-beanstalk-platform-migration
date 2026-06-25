#!/usr/bin/env bash
#
# swap-and-monitor.sh
# Swaps CNAMEs between blue and green (instant traffic cutover), then watches
# green health briefly. Blue is intentionally NOT terminated here: it is kept
# for the retention window so a swap-back is possible.
#
# Usage: ./swap-and-monitor.sh <blue-env-name> <green-env-name>
set -euo pipefail
BLUE="${1:?blue env name required}"
GREEN="${2:?green env name required}"

echo "==> Swapping CNAMEs: $BLUE  <->  $GREEN"
aws elasticbeanstalk swap-environment-cnames \
  --source-environment-name "$BLUE" \
  --destination-environment-name "$GREEN"

echo "==> Monitoring green health post-swap (blue retained for rollback)..."
for i in $(seq 1 10); do
  HEALTH=$(aws elasticbeanstalk describe-environments \
    --environment-names "$GREEN" --query 'Environments[0].Health' --output text)
  echo "[$i] green health: $HEALTH"
  sleep 15
done

echo "==> If healthy through the retention window, terminate blue:"
echo "    aws elasticbeanstalk terminate-environment --environment-name $BLUE"
