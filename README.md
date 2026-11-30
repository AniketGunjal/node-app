# End-to-End CI/CD for a Node.js Application

A portfolio demonstration of automated delivery using **GitHub, Jenkins, Docker, Docker Hub, Terraform and Kubernetes**.

> **Project status:** Source and deployment configuration are prepared. A successful live Jenkins/Kubernetes run must be completed before claiming verified deployment results.

## Architecture

```text
Developer push -> GitHub -> Jenkins
                           |
                           +-> Install dependencies & run tests
                           +-> Build versioned Docker image
                           +-> Push image to Docker Hub
                           +-> Terraform provisions Kubernetes resources
                           +-> Verify rollout and service
```

## Repository contents

- `app.js` — Node.js HTTP application with a health endpoint
- `test/app.test.js` — automated tests using Node's built-in test runner
- `Dockerfile` — lightweight, non-root Node.js container
- `Jenkinsfile` — declarative pipeline for test, build, push, deploy and verification
- `terraform/` — Kubernetes namespace, Deployment and Service managed as code

## Pipeline stages

1. Checkout source from GitHub.
2. Install dependencies and run automated tests.
3. Build a versioned Docker image.
4. Authenticate to Docker Hub and push the image.
5. Apply Kubernetes resources with Terraform.
6. Verify rollout status and list Pods and Service.

## Prerequisites

- Linux Jenkins agent with Git, Node.js 18+, Docker CLI/daemon, Terraform 1.5+ and kubectl
- Kubernetes cluster reachable from the Jenkins agent
- Docker Hub repository
- Jenkins username/password credential named `dockerhub-creds`
- Jenkins secret-file credential named `kubeconfig`

The Jenkins agent user must be allowed to use Docker. Give the Kubernetes identity only the permissions required to manage this application's namespace and resources.

## Run locally

```bash
npm install
npm test
npm start
```

Open `http://localhost:3000` and `http://localhost:3000/health`.

## Configure Jenkins

1. Create a Pipeline job connected to this GitHub repository.
2. Add `dockerhub-creds` as a Username with password credential.
3. Add `kubeconfig` as a Secret file credential containing a valid kubeconfig.
4. Ensure the agent has the required tools and cluster connectivity.
5. Run the pipeline and inspect each stage in the Jenkins console.

## Terraform resources

Terraform uses the Kubernetes provider to create:
- Namespace: `node-app`
- Deployment: `node-app` with two replicas
- Service: `node-app` (ClusterIP, port 80 to container port 3000)

Manual apply:

```bash
terraform -chdir=terraform init
terraform -chdir=terraform plan -var="image=YOUR_DOCKERHUB_USER/node-app:TAG" -var="kubeconfig_path=$HOME/.kube/config"
terraform -chdir=terraform apply -var="image=YOUR_DOCKERHUB_USER/node-app:TAG" -var="kubeconfig_path=$HOME/.kube/config"
```

## Security and evidence

- Never commit Docker Hub tokens or kubeconfig files.
- The image tag is the Jenkins build number.
- This repository contains deployment configuration; it does not by itself prove a live deployment. Add genuine Jenkins build and Kubernetes screenshots after running it successfully.
