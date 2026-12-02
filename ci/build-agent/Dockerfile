FROM docker:28-cli AS docker-tools
FROM phoenix-terraform-agent:1.17.2 AS aws-tools

FROM jenkins/inbound-agent:jdk21

USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends git ca-certificates && \
    rm -rf /var/lib/apt/lists/*

COPY --from=docker-tools /usr/local/bin/docker /usr/local/bin/docker

COPY --from=docker-tools /usr/local/libexec/docker/cli-plugins/ /usr/local/libexec/docker/cli-plugins/

COPY --from=aws-tools /usr/local/aws-cli /usr/local/aws-cli

RUN ln -sf /usr/local/aws-cli/v2/current/bin/aws /usr/local/bin/aws

COPY --from=aquasec/trivy:0.76.2 /usr/local/bin/trivy /usr/local/bin/trivy

USER jenkins

RUN docker --version && \
    aws --version && \
    trivy --version
