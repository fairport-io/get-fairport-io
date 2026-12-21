#!/bin/bash
set -e
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Load only the manifest writer and redirect its output into the test directory.
sed -n '/^write_server_manifests () {/,/^}/p' setup |
    sed 's|/var/lib/rancher/rke2/server/manifests|./manifests|g' > "$tmp/writer.sh"
cd "$tmp"
source ./writer.sh
info () { :; }
RKE2_CILIUM_DEVICES=frontend

RKE2_TYPE=agent write_server_manifests
test ! -e manifests

mkdir manifests
RKE2_TYPE=server write_server_manifests
grep -q 'devices: "frontend"' manifests/rke2-cilium-config.yaml
grep -Fxq '        - --nodelabels=node-role.kubernetes.io/control-plane=true' manifests/rke2-coredns-config.yaml
