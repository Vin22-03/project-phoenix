FROM hashicorp/terraform:1.17.2 AS terraform-runtime

FROM jenkins/inbound-agent:jdk21

USER root

COPY --from=terraform-runtime /bin/terraform /usr/local/bin/terraform

RUN apt-get update && \
    apt-get install -y --no-install-recommends git curl unzip && \
    rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://awscli.amazonaws.com/awscli-exe-linux-x86_64-2.42.4.zip -o /tmp/awscliv2.zip && \
    unzip -q /tmp/awscliv2.zip -d /tmp && \
    /tmp/aws/install && \
    rm -rf /tmp/aws /tmp/awscliv2.zip

USER jenkins

RUN terraform version && aws --version
