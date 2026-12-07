# IaC Toolbox Container (Red Hat UBI 10)

An enterprise-ready container image built on **Red Hat Universal Base Image (UBI) 10 Standard** that bundles **Ansible**, **ansible-lint**, **Terraform**, and **TFLint** along with pre-installed Ansible collections and a local Terraform provider mirror.

Designed for local Infrastructure-as-Code (IaC) development and CI/CD pipelines using either **Docker** or **Podman**.

---

## Repository Structure

```text
.
├── Dockerfile
├── providers.tf
├── terraformrc
└── README.md
```

* **`Dockerfile`**: Builds the UBI 10 image, installs tools, configures the `ansible` user, and populates the local Terraform provider mirror.
* **`providers.tf`**: Defines the Terraform providers and pinned versions pre-cached into the image during the build.
* **`terraformrc`**: Copied to `/home/ansible/.terraformrc` to configure Terraform to resolve cached providers from the local filesystem mirror first, with direct registry fallback for any other providers.

---

## Included Tools & Configuration

* **Base Image:** `redhat.com` (uses standard `dnf` and inherits the default `/bin/bash` shell)
* **User:** Non-root user `ansible` (UID `1000` / GID `1000`)
* **Working Directory:** `/workspace`
* **Runtime & Utilities:** Python 3.12, `pip3`, `git`, `openssh-clients`, `unzip`, `tar`, `gzip`
* **Installed Tools:**
  * **Ansible** & **ansible-lint** (installed via `pip3`)
  * **Terraform CLI** (default: `1.17.3`, configurable at build time)
  * **TFLint CLI** (default: `0.66.0`, configurable at build time)
* **Pre-installed Ansible Collections** (under `/home/ansible/.ansible/collections`):
  * `community.general`
  * `ansible.posix`
* **Pre-cached Terraform Providers** (mirrored under `/home/ansible/.terraform.d/providers`):
  * `hashicorp/aws` (`6.75.0`)
  * `hashicorp/helm` (`3.3.0`)
  * `vmware/vsphere` (`2.18.0`)
  * `hashicorp/local` (`2.9.1`)
  * `hashicorp/random` (`3.9.1`)

---

## Build Instructions

### Standard Build (`amd64` / `x86_64`)

```bash
docker build -t iac-toolbox:latest .
# or with Podman
podman build -t iac-toolbox:latest .
```

### Custom Versions or ARM64 Architecture

Override `TERRAFORM_VERSION`, `TFLINT_VERSION`, or `TARGETARCH` using `--build-arg`:

```bash
docker build \
  --build-arg TERRAFORM_VERSION=1.17.3 \
  --build-arg TFLINT_VERSION=0.66.0 \
  --build-arg TARGETARCH=arm64 \
  -t iac-toolbox:latest .
```

---

## Usage

Because the image inherits the default `/bin/bash` behavior from Red Hat UBI 10 without a restrictive `ENTRYPOINT`, you can either launch an interactive shell or pass commands directly.

### Interactive Shell

```bash
docker run --rm -it -v "$(pwd):/workspace" iac-toolbox:latest
```

### Linting Code

Mount your local project directory to `/workspace` and run `ansible-lint` or `tflint`:

```bash
# Lint Ansible playbooks and roles
docker run --rm -v "$(pwd):/workspace" iac-toolbox:latest ansible-lint

# Initialize TFLint plugins and lint Terraform files
docker run --rm -v "$(pwd):/workspace" iac-toolbox:latest sh -c "tflint --init && tflint"
```

### Running Terraform & Ansible

```bash
# Terraform workflow (uses pre-cached providers from ~/.terraform.d/providers)
docker run --rm -v "$(pwd):/workspace" iac-toolbox:latest terraform init
docker run --rm -v "$(pwd):/workspace" iac-toolbox:latest terraform plan

# Ansible playbook execution (mounting local SSH keys read-only)
docker run --rm \
  -v "$(pwd):/workspace" \
  -v "${HOME}/.ssh:/home/ansible/.ssh:ro" \
  iac-toolbox:latest ansible-playbook -i inventory.ini site.yml
```

### Inspect Image Metadata Labels

```bash
docker image inspect iac-toolbox:latest --format '{{json .Config.Labels}}'
```

---

## Host Compatibility Notes

* **SELinux (RHEL / Fedora / Rocky / AlmaLinux):** Append `:Z` to volume mounts so the container can read and write files in `/workspace`:
  ```bash
  podman run --rm -v "$(pwd):/workspace:Z" iac-toolbox:latest ansible-lint
  ```
* **Rootless Podman:** Add `--userns=keep-id` so your host UID maps cleanly to the `ansible` (`1000`) user inside the container:
  ```bash
  podman run --rm --userns=keep-id -v "$(pwd):/workspace:Z" iac-toolbox:latest terraform plan
  ```

---

## Customization

* **Updating or Adding Terraform Providers:** Edit `providers.tf` with the desired provider versions and add the corresponding registry paths to the `include` list in `terraformrc`, then rebuild the image.
* **Additional Ansible Collections:** Append collection names to the `ansible-galaxy collection install` command in the `Dockerfile`, or copy a `requirements.yml` file into the build context and run `ansible-galaxy collection install -r requirements.yml`.
* **Offline TFLint Plugins:** Copy your `.tflint.hcl` file into `/workspace` during the image build and run `tflint --init` as the `ansible` user to pre-cache provider rulesets inside `/home/ansible/.tflint.d`.
