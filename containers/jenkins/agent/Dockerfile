# Alloy is copied from its release image to check the Alloy configs.
FROM grafana/alloy:v1.22.0 AS alloy
# Trivy is copied from its release image to scan the container images.
FROM aquasec/trivy:0.77.0 AS trivy

# Tools for checking the other homelab repositories, each copied from its own
# release image.
FROM docker:29-cli AS docker
FROM caddy:2.10-alpine AS caddy
FROM prom/prometheus:v3.16.0 AS prometheus
FROM registry.k8s.io/kustomize/kustomize:v5.8.1 AS kustomize
FROM hashicorp/terraform:1.14 AS terraform
FROM node:24-bookworm-slim AS node

# The standard agent plus the tools our pipeline needs.
FROM jenkins/inbound-agent:3396.ve02b_5cde31b_2-5-jdk21

# Installing packages needs root.
USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends shellcheck python3-venv \
    && rm -rf /var/lib/apt/lists/* \
    && python3 -m venv /opt/tools \
    && /opt/tools/bin/pip install --no-cache-dir ruff pytest yamllint ansible-core \
    && ln -s /opt/tools/bin/ruff /opt/tools/bin/pytest /opt/tools/bin/yamllint /opt/tools/bin/ansible-playbook /usr/local/bin/

COPY --from=alloy /bin/alloy /usr/local/bin/alloy
COPY --from=trivy /usr/local/bin/trivy /usr/local/bin/trivy
# Only reads Compose files: the agent has no Docker daemon.
COPY --from=docker /usr/local/bin/docker /usr/local/bin/docker
COPY --from=docker /usr/local/libexec/docker/cli-plugins/docker-compose /usr/local/libexec/docker/cli-plugins/docker-compose
COPY --from=caddy /usr/bin/caddy /usr/local/bin/caddy
COPY --from=prometheus /bin/promtool /usr/local/bin/promtool
COPY --from=kustomize /app/kustomize /usr/local/bin/kustomize
COPY --from=terraform /bin/terraform /usr/local/bin/terraform
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s /usr/local/lib/node_modules/corepack/dist/corepack.js /usr/local/bin/corepack

# Run builds as the unprivileged user again.
USER jenkins