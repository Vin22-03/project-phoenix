#!/usr/bin/env bash
set -euo pipefail

export PATH="$PWD/.deploy-tools:$PATH"
export KUBECONFIG="$(mktemp)"

TMP=$(mktemp -d)
PF_PID=""

cleanup() {
  if [ -n "$PF_PID" ]; then
    kill "$PF_PID" 2>/dev/null || true
  fi
  rm -f "$KUBECONFIG"
  rm -rf "$TMP"
}

trap cleanup EXIT

: "${IMAGE_TAG:?Missing image tag}"

aws sts get-caller-identity

aws eks update-kubeconfig \
  --region ap-southeast-2 \
  --name phoenix-eks \
  --alias phoenix-eks

kubectl auth can-i patch deployments/phoenix-backend \
  -n phoenix-dev

PREVIOUS_REVISION=$(helm list \
  -n phoenix-dev \
  --deployed \
  --filter '^phoenix-app$' |
  awk 'NR==2 {print $3}')

[[ "$PREVIOUS_REVISION" =~ ^[0-9]+$ ]]

helm lint deploy/helm/phoenix-app

helm upgrade phoenix-app deploy/helm/phoenix-app \
  -n phoenix-dev \
  --set-string backend.image.tag="$IMAGE_TAG" \
  --set-string frontend.image.tag="$IMAGE_TAG" \
  --atomic \
  --wait \
  --timeout 5m \
  --history-max 10

smoke_test() {
  kubectl port-forward \
    -n phoenix-dev \
    --address 127.0.0.1 \
    svc/phoenix-frontend :8080 \
    > "$TMP/port-forward.log" 2>&1 &

  PF_PID=$!

  for i in $(seq 1 20); do
    PORT=$(sed -n 's/^Forwarding from 127.0.0.1:\([0-9]*\).*/\1/p' \
      "$TMP/port-forward.log" | head -n 1)

    if [ -n "$PORT" ] && kill -0 "$PF_PID" 2>/dev/null; then
      if curl -fsS --max-time 5 "http://127.0.0.1:$PORT/" \
        -o /dev/null &&
        curl -fsS --max-time 5 \
        "http://127.0.0.1:$PORT/api/products" \
        -o "$TMP/products.json" &&
        grep -q 'Wireless headphones' "$TMP/products.json"; then
        return 0
      fi
    fi

    sleep 3
  done

  return 1
}

if kubectl rollout status deployment/phoenix-backend \
    -n phoenix-dev --timeout=180s &&
   kubectl rollout status deployment/phoenix-frontend \
    -n phoenix-dev --timeout=180s &&
   smoke_test; then

  echo "Deployment and smoke tests passed."
else
  echo "Validation failed. Rolling back to revision $PREVIOUS_REVISION"

  helm rollback phoenix-app "$PREVIOUS_REVISION" \
    -n phoenix-dev --wait --timeout 5m

  exit 1
fi

helm history phoenix-app -n phoenix-dev
kubectl get pods -n phoenix-dev
