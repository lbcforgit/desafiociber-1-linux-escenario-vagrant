#!/usr/bin/env bash
set -euo pipefail
ip netns add ciberfp
trap 'ip netns del ciberfp; ip link del aula0 2>/dev/null || true' ERR
ip link add aula0 type veth peer name archivo0
ip link set archivo0 netns ciberfp
ip addr add 198.18.42.1/30 dev aula0
ip link set aula0 up
ip -n ciberfp link set lo up
ip -n ciberfp addr add 198.18.42.2/30 dev archivo0
ip -n ciberfp link set archivo0 up
