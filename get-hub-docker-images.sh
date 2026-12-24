#!/bin/sh

# deliverables
export LDI_ORCHESTRATOR=docker.io/openldes/ldi-orchestrator
export LDI_ORCHESTRATOR_TAG=3.2.4-SNAPSHOT
export LDES_SERVER=docker.io/openldes/ldes-server
export LDES_SERVER_TAG=4.2.3-SNAPSHOT
docker pull $LDI_ORCHESTRATOR:$LDI_ORCHESTRATOR_TAG
docker pull $LDES_SERVER:$LDES_SERVER_TAG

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
docker pull ghcr.io/julianrojas87/gtfs2ldes-js:latest
docker pull mongo:latest
docker pull nginx:latest
docker pull apache/nifi:latest
docker pull ghcr.io/navikt/mock-oauth2-server:8.1.0
