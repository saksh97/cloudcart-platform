# CloudCart Platform

> **An end-to-end AWS DevOps, Kubernetes, and GitOps learning project.**

CloudCart is a demonstration e-commerce application designed to showcase
how an application can be built, containerized, deployed, monitored, and
operated on AWS using modern DevOps practices.

The platform will run on **Amazon EKS**, use **Amazon RDS for
PostgreSQL**, and follow a GitOps delivery model with **GitHub Actions
for CI** and **Argo CD for CD**.

This repository contains the application and the engineering
implementation. Its companion repository, `cloudcart-visualizer`,
explains the project through visual diagrams and beginner-friendly
walkthroughs.

## Project objectives

-   Provision AWS infrastructure using Terraform.
-   Configure administration and Linux tasks using Ansible.
-   Develop a frontend and backend e-commerce application.
-   Store application data in PostgreSQL on Amazon RDS.
-   Package application components as Docker images.
-   Build and publish images using GitHub Actions and Amazon ECR.
-   Authenticate GitHub Actions to AWS using OIDC rather than long-lived
    AWS access keys.
-   Deploy workloads to Amazon EKS using Kubernetes manifests.
-   Use Argo CD to continuously reconcile the cluster with Git.
-   Monitor the platform using Prometheus and Grafana.
-   Test customer journeys, deployment failures, rollback, and
    operational recovery.

## Architecture overview

``` mermaid
flowchart TD
    DEV[Developer] --> APP[Application source]
    APP --> GH[GitHub]
    GH --> CI[GitHub Actions CI]
    CI --> TEST[Build / Test / Scan]
    TEST --> ECR[Amazon ECR]
    CI --> GIT[Update deployment manifests]
    GIT --> ARGO[Argo CD]
    ARGO --> EKS[Amazon EKS]
    ECR --> EKS

    USER[Customer] --> ALB[AWS Load Balancer]
    ALB --> FRONT[Frontend]
    FRONT --> API[Backend APIs]
    API --> RDS[(Amazon RDS PostgreSQL)]

    EKS --> PROM[Prometheus]
    PROM --> GRAF[Grafana]

    TF[Terraform] --> AWS[AWS infrastructure]
    AWS --> EKS
    AWS --> RDS
    ANS[Ansible] --> BASTION[Bastion configuration]
```

**CI/CD design:** GitHub Actions builds, tests, scans, and publishes
application images to ECR. It then updates the desired image reference
in Git. Argo CD watches the Git-managed Kubernetes configuration and
synchronizes the cluster. GitHub Actions does not directly deploy
application workloads with `kubectl` in this GitOps workflow.

## Technology stack

  Area                           Technology
  ------------------------------ ---------------------------
  Cloud                          Amazon Web Services (AWS)
  Infrastructure as Code         Terraform
  Configuration management       Ansible
  Compute / orchestration        Amazon EKS, Kubernetes
  Containerization               Docker
  Container registry             Amazon ECR
  Application database           PostgreSQL on Amazon RDS
  Continuous integration         GitHub Actions
  AWS CI authentication          GitHub OIDC / IAM role
  GitOps continuous delivery     Argo CD
  Monitoring                     Prometheus
  Dashboards and visualization   Grafana
  Administration                 Linux, SSH, Bastion Host

The application framework, programming language, frontend/backend
libraries, and any additional security-scanning tools will be recorded
here once finalized. Avoid assuming a tool is implemented just because
it appears in a future plan.

## Repository structure

The structure below is the intended organization and may evolve as
implementation decisions are finalized.

``` text
cloudcart-platform/
├── application/
│   ├── frontend/
│   └── backend/
├── infrastructure/
│   └── terraform/
│       ├── bootstrap/
│       ├── modules/
│       └── environments/
├── configuration/
│   └── ansible/
│       ├── inventory/
│       ├── playbooks/
│       └── roles/
├── containers/
│   ├── frontend/
│   └── backend/
├── .github/
│   └── workflows/
├── kubernetes/
│   ├── base/
│   └── overlays/
├── gitops/
│   └── argocd/
├── monitoring/
│   ├── prometheus/
│   └── grafana/
├── docs/
│   ├── architecture/
│   ├── setup/
│   ├── operations/
│   └── troubleshooting/
└── README.md
```

## Implementation plan

The project is tracked through 30 tasks in seven phases.

### Phase 1 --- Project foundation

-   [ ] Finalize architecture and technology choices.
-   [ ] Create both GitHub repositories.
-   [ ] Create project README and documentation.
-   [ ] Design application data flow.

### Phase 2 --- AWS infrastructure

-   [ ] Configure Terraform remote state.
-   [ ] Build VPC and subnets.
-   [ ] Provision Bastion Host.
-   [ ] Provision EKS with one worker node.
-   [ ] Provision RDS and security resources.

### Phase 3 --- Configuration management

-   [ ] Configure Ansible inventory.
-   [ ] Automate bastion configuration.
-   [ ] Implement Linux administration playbooks.

### Phase 4 --- Application development

-   [ ] Build frontend.
-   [ ] Build backend APIs.
-   [ ] Configure PostgreSQL.
-   [ ] Create Dockerfiles.

### Phase 5 --- CI/CD and GitOps

-   [ ] Configure GitHub Actions CI.
-   [ ] Configure ECR authentication using OIDC.
-   [ ] Create Kubernetes manifests.
-   [ ] Install Argo CD.
-   [ ] Implement automated GitOps synchronization.

### Phase 6 --- Monitoring and visualization

-   [ ] Install Prometheus and Grafana.
-   [ ] Configure application metrics.
-   [ ] Create dashboards and alerts.
-   [ ] Build the visualizer website.

### Phase 7 --- Testing and final delivery

-   [ ] Test complete customer journey.
-   [ ] Simulate deployment failures.
-   [ ] Test rollback.
-   [ ] Document troubleshooting and RCA.
-   [ ] Record final project demonstration.

**Progress baseline:** 7% overall. Phase 1 is at 2/4; subsequent phases
are pending. Progress will be updated only when tasks are implemented,
tested, and documented.

## Planned delivery workflow

1.  A developer commits application changes to GitHub.
2.  GitHub Actions runs the CI workflow.
3.  The workflow builds and validates the application and creates Docker
    images.
4.  GitHub Actions authenticates to AWS through OIDC and publishes
    images to ECR.
5.  The workflow updates the image reference in the Git-managed
    deployment configuration.
6.  Argo CD detects the desired-state change and synchronizes the EKS
    cluster.
7.  Kubernetes runs the updated application workloads.
8.  Prometheus collects metrics and Grafana presents dashboards and
    alerts.

The exact workflow, image-tagging strategy, scanning stages, and
synchronization policies will be documented as they are implemented.

## Infrastructure and security principles

-   Use Terraform remote state with appropriate access controls and
    state protection.
-   Separate public and private network resources according to their
    roles.
-   Restrict administrative access to the bastion host.
-   Keep worker nodes and the database in appropriately protected
    network segments.
-   Apply least-privilege IAM permissions.
-   Use GitHub OIDC for CI-to-AWS authentication; avoid storing
    long-lived AWS access keys in GitHub.
-   Store credentials and sensitive configuration outside source
    control.
-   Never commit Terraform state files, private keys, passwords, or
    secrets.
-   Review AWS costs and clean up resources when they are not required.

## Getting started

This repository is under active development. Setup instructions will be
added with each implementation phase.

Before deploying:

1.  Confirm the AWS account, region, and required permissions.
2.  Configure the Terraform backend and state access.
3.  Review the infrastructure plan and expected AWS costs.
4.  Provision infrastructure in the documented order.
5.  Configure application secrets and database connectivity securely.
6.  Follow the deployment and validation guides in `docs/`.

Do not apply infrastructure or deployment commands until the
corresponding configuration and prerequisites have been reviewed.

## Documentation

Operational guides will be maintained in `docs/`, including:

-   Architecture and data-flow diagrams.
-   AWS infrastructure provisioning.
-   Terraform backend and state management.
-   Ansible inventory and playbook usage.
-   Local application development.
-   Docker build and run instructions.
-   GitHub Actions and OIDC setup.
-   EKS and Kubernetes deployment.
-   Argo CD installation and synchronization.
-   Monitoring, alerting, troubleshooting, and rollback.

## Companion repository

**CloudCart Visualizer:**
`https://github.com/<YOUR_GITHUB_USERNAME>/cloudcart-visualizer`

The visualizer provides a beginner-friendly explanation of the
architecture and implementation.

## Disclaimer

CloudCart is an educational demonstration project, not a
production-ready e-commerce platform. It does not claim production
security, availability, scalability, or compliance. AWS resources can
incur charges. Review IAM, network exposure, database access, resource
sizing, and cleanup procedures before deployment.

------------------------------------------------------------------------

*CloudCart --- From source code to a monitored application on Amazon
EKS, delivered through GitOps.*
