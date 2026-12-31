#!/usr/bin/env bash
set -euo pipefail

NS="aptispace-prod"
URL="http://127.0.0.1:8080/"

echo "1/4 Waiting for webapp-v1 (4 replicas) and webapp-v2 (1 replica) rollouts..."
kubectl rollout status deployment/webapp-v1 -n "${NS}" --timeout=90s
kubectl rollout status deployment/webapp-v2 -n "${NS}" --timeout=90s

echo "2/4 Checking active Endpoints count (expected 5: 4 v1 + 1 v2 Canary)..."
ready_count=""
ready_count=$(kubectl get endpoints webapp-svc -n "${NS}" -o json | jq '[.subsets[]?.addresses[]?] | length')
if [[ "${ready_count}" -ne 5 ]]; then
  echo "FAIL: expected 5 ready endpoints, found ${ready_count}" >&2
  exit 1
fi
echo "OK: ${ready_count} ready endpoints bound to webapp-svc (80% v1 / 20% v2 Canary)."

echo "3/4 Sampling HTTP traffic split across 20 requests..."
v1_hits=0
v2_hits=0
for ((i = 1; i <= 20; i++)); do
  body=""
  body=$(curl -fsS "${URL}")
  if [[ "${body}" == *"version=v2"* ]]; then
    v2_hits=$((v2_hits + 1))
  else
    v1_hits=$((v1_hits + 1))
  fi
done
echo "Observed traffic split: v1=${v1_hits}/20, v2=${v2_hits}/20"

echo "4/4 Chaos Monkey: deleting one v1 Pod and verifying automatic self-healing..."
victim=""
victim=$(kubectl get pods -n "${NS}" -l "app.kubernetes.io/name=webapp,track=stable" -o jsonpath='{.items[0].metadata.name}')
kubectl delete pod "${victim}" -n "${NS}" --wait=false
kubectl rollout status deployment/webapp-v1 -n "${NS}" --timeout=90s

after_count=""
after_count=$(kubectl get endpoints webapp-svc -n "${NS}" -o json | jq '[.subsets[]?.addresses[]?] | length')
if [[ "${after_count}" -ne 5 ]]; then
  echo "FAIL: expected 5 endpoints after self-healing, found ${after_count}" >&2
  exit 1
fi
echo "SUCCESS: Chaos Monkey self-healing verified (5/5 endpoints restored)."
