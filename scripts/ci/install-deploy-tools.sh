#!/usr/bin/env bash
set -euo pipefail

KUBECTL_VERSION="v1.37.3"
HELM_VERSION="v3.19.0"

DEST="${1:?Provide installation directory}"
mkdir -p "$DEST"
DEST="$(cd "$DEST" && pwd)"

case "$(uname -m)" in
  x86_64) ARCH=amd64 ;;
  aarch64) ARCH=arm64 ;;
  *) echo "Unsupported architecture"; exit 1 ;;
esac

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cd "$TMP"

echo "Installing kubectl..."

URL="https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${ARCH}/kubectl"

curl -fsSL "$URL" -o kubectl
curl -fsSL "$URL.sha256" -o kubectl.sha256

echo "$(cat kubectl.sha256)  kubectl" | sha256sum -c -

install -m 755 kubectl "$DEST/kubectl"

echo "Installing Helm..."

FILE="helm-${HELM_VERSION}-linux-${ARCH}.tar.gz"

curl -fsSL "https://get.helm.sh/$FILE" -o "$FILE"
curl -fsSL "https://get.helm.sh/$FILE.sha256sum" -o "$FILE.sha256sum"

sha256sum -c "$FILE.sha256sum"

tar -xzf "$FILE"

install -m 755 "linux-${ARCH}/helm" "$DEST/helm"

"$DEST/kubectl" version --client
"$DEST/helm" version --short

echo "Deployment tools installed successfully."
