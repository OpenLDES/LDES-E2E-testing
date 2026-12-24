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
docker pull ghcr.io/julianrojas87/gtfs2ldes-js:latest
docker pull mongo:latest
docker pull nginx:stable
docker pull apache/nifi:latest
docker pull ghcr.io/navikt/mock-oauth2-server:8.1.0
