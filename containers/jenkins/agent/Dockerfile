# Alloy is copied from its release image to check the Alloy configs.
FROM grafana/alloy:v1.22.0 AS alloy
# Trivy is copied from its release image to scan the container images.
FROM aquasec/trivy:0.77.0 AS trivy

# The standard agent plus the tools our pipeline needs.
FROM jenkins/inbound-agent:3396.ve02b_5cde31b_2-5-jdk21

# Installing packages needs root.
USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends shellcheck python3-venv \
    && rm -rf /var/lib/apt/lists/* \
    && python3 -m venv /opt/tools \
    && /opt/tools/bin/pip install --no-cache-dir ruff pytest yamllint \
    && ln -s /opt/tools/bin/ruff /opt/tools/bin/pytest /opt/tools/bin/yamllint /usr/local/bin/

COPY --from=alloy /bin/alloy /usr/local/bin/alloy
COPY --from=trivy /usr/local/bin/trivy /usr/local/bin/trivy

# Run builds as the unprivileged user again.
USER jenkins