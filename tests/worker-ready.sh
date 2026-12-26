#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
sed -n '/^k8s_is_healthy () {/,/^}/p' setup | sed "s|/etc/rancher/rke2/config.yaml|$tmp/config|" > "$tmp/ready"
source "$tmp/ready"
RKE2_TYPE=agent
timeout() { shift; "$@"; }
fpk() { [[ "$*" == "wait --for=condition=Ready --timeout=0 node/worker" && "$ready" == True ]]; }
echo 'node-name: "worker"' > "$tmp/config"
ready=True k8s_is_healthy
if ready=False k8s_is_healthy; then exit 1; fi
: > "$tmp/config"
if ready=True k8s_is_healthy; then exit 1; fi
