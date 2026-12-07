FROM redhat/ubi10:latest

ARG TERRAFORM_VERSION=1.17.3
ARG TFLINT_VERSION=0.66.0
ARG TARGETARCH=amd64

LABEL org.opencontainers.image.title="IaC Toolbox" \
      org.opencontainers.image.description="Red Hat UBI 10 container with Ansible, ansible-lint, Terraform, and TFLint" \
      io.iac.tools="ansible,ansible-lint,terraform,tflint" \
      io.iac.terraform.version="${TERRAFORM_VERSION}" \
      io.iac.terraform.providers="aws,helm,local,random,vsphere" \
      io.iac.tflint.version="${TFLINT_VERSION}"

RUN dnf install -y \
    python3 \
    python3-pip \
    git \
    unzip \
    openssh-clients \
    && dnf clean all \
    && rm -rf /var/cache/dnf

RUN pip3 install --no-cache-dir --upgrade pip && \
    pip3 install --no-cache-dir \
    ansible \
    ansible-lint

RUN curl -fsSL "https://hashicorp.com{TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_${TARGETARCH}.zip" -o /tmp/terraform.zip && \
    unzip /tmp/terraform.zip -d /usr/local/bin/ && \
    rm -f /tmp/terraform.zip

RUN curl -fsSL "https://github.com{TFLINT_VERSION}/tflint_linux_${TARGETARCH}.zip" -o /tmp/tflint.zip && \
    unzip /tmp/tflint.zip -d /usr/local/bin/ && \
    rm -f /tmp/tflint.zip

RUN groupadd -g 1000 ansible && \
    useradd -u 1000 -g ansible -m -s /bin/bash ansible && \
    mkdir -p /workspace /home/ansible/.ansible /home/ansible/.terraform.d/providers && \
    chown -R ansible:ansible /workspace /home/ansible

COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint.sh

USER ansible

WORKDIR /workspace

RUN ansible-galaxy collection install \
    community.general \
    ansible.posix

COPY --chown=ansible:ansible providers.tf /tmp/tf-mirror/providers.tf
COPY --chown=ansible:ansible terraformrc /home/ansible/.terraformrc

RUN terraform -chdir=/tmp/tf-mirror providers mirror -platform=linux_${TARGETARCH} /home/ansible/.terraform.d/providers && \
    rm -rf /tmp/tf-mirror
