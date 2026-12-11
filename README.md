# Cortex Cloud + Jenkins POC

A small Node.js repository intended for an authorized Cortex Cloud code-scanning proof of concept.

## Files

- `app.js` — minimal Express application with `/` and `/health` routes.
- `package.json` — Node.js manifest for dependency/SCA inventory.
- `Dockerfile` — sample container build definition.
- `terraform/main.tf` — local-only Terraform example; it does not provision cloud resources.
- `Jenkinsfile` — Jenkins pipeline using the Cortex Unified CLI flow shared for this POC.

## GitHub setup

1. Create a repository named `cortex-jenkins-poc`.
2. Upload these files to the repository root, preserving the `terraform/` folder.
3. Commit them to the `main` branch.
4. Copy the HTTPS clone URL.

## Jenkins prerequisites

- Jenkins agent must support Docker Pipeline and be able to run the `cimg/node:22.17.0` container.
- The agent/container needs outbound HTTPS access to the Cortex API and download endpoint.
- Create two Jenkins **Secret text** credentials:
  - ID `CORTEX_API_KEY` — the Cortex API key value.
  - ID `CORTEX_API_KEY_ID` — the numeric Cortex API key ID.
- Do not put API keys in this repository or in the Jenkinsfile.

## Before running

Edit the `environment` section in `Jenkinsfile`:

- `REPO_ID`: `GITHUB_OWNER/cortex-jenkins-poc`
- `REPO_URL`: repository HTTPS URL, e.g. `https://github.com/GITHUB_OWNER/cortex-jenkins-poc.git`
- `REPO_BRANCH`: `main` (change if your default branch differs)
- `CORTEX_API_URL`: verify this is the API base URL for your Cortex tenant.

Create a Jenkins Pipeline job configured as **Pipeline script from SCM**, select Git, enter the repository URL and branch `main`, and set Script Path to `Jenkinsfile`.

## Important notes

- The scan command follows the CLI-based example provided for this POC. Confirm the CLI options and supported scan types against the version enabled for your Cortex tenant.
- The sample Terraform file is local-only and does not create cloud infrastructure.
- This repository contains no real secrets. Add only synthetic test data if you later want to test secret detection; never commit real credentials.
- A successful CLI invocation does not guarantee every scanner category is enabled in the tenant. Verify the scan output and Cortex Cloud findings.
