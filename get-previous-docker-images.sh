#!/bin/sh

# deliverables
docker pull ghcr.io/openldes/ldi-orchestrator:latest
docker pull ghcr.io/openldes/ldesserver:latest

# historical deliverables (for upgrade tests)
docker pull docker.io/openldes/ldi-workbench-nifi:latest
docker pull docker.io/openldes/ldi-orchestrator:3.0.0
docker pull docker.io/openldes/ldes-server:4.0.0

# support
docker pull ghcr.io/openldes/ldes-server-simulator:latest
docker pull ghcr.io/openldes/mongodb-rest-api:latest
docker pull ghcr.io/openldes/test-message-generator:latest
docker pull ghcr.io/openldes/test-message-sink:latest

# external
docker pull ghcr.io/julianrojas87/gtfs2ldes-js:20230306T2329
docker pull mongo:6.0.5
docker pull nginx:1.24.0
docker pull apache/nifi:1.21.0
