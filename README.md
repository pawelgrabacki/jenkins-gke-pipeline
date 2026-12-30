# jenkins-gke-pipeline
![GCP](https://img.shields.io/badge/Google_Cloud-4285F4?logo=googlecloud&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-7B42BC?logo=terraform&logoColor=white)
![Jenkins](https://img.shields.io/badge/Jenkins-D24939?logo=jenkins&logoColor=white)
![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?logo=kubernetes&logoColor=white)
![Helm](https://img.shields.io/badge/Helm-0F1689?logo=helm&logoColor=white)
![Prometheus](https://img.shields.io/badge/Prometheus-E6522C?logo=prometheus&logoColor=white)
![Grafana](https://img.shields.io/badge/Grafana-F46800?logo=grafana&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)

A small Python/Flask web app with a full CI/CD pipeline. When code is pushed to `main`, Jenkins tests it, packages it as a Docker image, publishes the image to Google Artifact Registry and deploys it to a Kubernetes cluster on Google Cloud (GKE). Jenkins itself runs in a Docker container on a Compute Engine VM.

## Demo
![cicdv2](docs/CI-CDv2.gif)

## Links

- [Devlog](DEVLOG.md)
- [Demo video #2: Helm deploy to GKE + live monitoring (Prometheus/Grafana)](https://www.youtube.com/watch?v=-w10LY3JEBU)
- [Demo video #1: end-to-end CI/CD run (PR merge -> deploy to GKE with kubectl)](https://www.youtube.com/watch?v=geyLtb3bk0M)
- [Jenkins-gke-pipeline GitHub project](https://github.com/users/pawelgrabacki/projects/20/views/2)  

## Tech stack

| Area | Tools |
|---|---|
| Cloud | Google Cloud (GCE, GKE Standard, Artifact Registry, IAP, VPC) |
| Infrastructure as Code | Terraform |
| CI/CD | Jenkins (declarative pipeline, running in Docker) |
| Containers | Docker |
| Orchestration | Kubernetes (GKE): Deployment, Service (LoadBalancer), namespaces |
| Application | Python, Flask |
| Quality | pytest, flake8 |
| Observability | Helm, Prometheus, Grafana |

## Progress

- [x] VPC, subnet, firewall, IAM (Terraform); Jenkins VM created with a gcloud script
- [x] Jenkins in Docker on GCE, access via IAP
- [x] Tests (pytest) + lint (flake8)
- [x] Artifact Registry
- [x] GKE Standard cluster (Terraform, VPC-native)
- [x] Jenkinsfile: lint, test (runs automatically on push)
- [x] Jenkinsfile: build, push image to Artifact Registry
- [x] Jenkinsfile: deploy to GKE dev namespace with Helm (`helm upgrade --install --set image.tag=$BUILD_NUMBER --wait`)
- [x] Monitoring: Prometheus + Grafana (kube-prometheus-stack installed with Helm), Grafana dashboards
- [ ] Environments: dev / test / prod (one Helm chart, values file per environment)
- [ ] Monitoring: uptime check on /health and alerts
 
## Architecture (Planned)
 
![Jenkins to GKE pipeline](docs/Architecture_04.svg)

## Repository structure

```
app/                Flask application (main.py)
tests/              pytest tests
charts/flask-app/   Helm chart for the app, deployed by Jenkins (values.yaml + values-dev/test/prod.yaml)
infra/bootstrap/    One-time bootstrap: GCS bucket for Terraform state
infra/terraform/    Terraform: VPC, firewall, GKE cluster, Artifact Registry, IAM
infra/jenkins/      Jenkins image (Dockerfile with gcloud, kubectl, Helm) + VM create/start/stop scripts
infra/monitoring/   kube-prometheus-stack (Prometheus + Grafana): values, dashboards, install/uninstall scripts
k8s/flask-app/      Old raw manifest, replaced by charts/flask-app (no longer used)
k8s/nginx-test/     Test deployment used to try out GKE before the real app
scripts/            Pipeline helper scripts (empty for now)
docs/               Architecture diagrams, screenshots
Dockerfile          App image
Jenkinsfile         CI/CD pipeline: lint, test, build, push, Helm deploy
requirements.txt    Python dependencies
DEVLOG.md           Project log with progress and screenshots
```

## Workflow

- **GitHub Flow**  main branch is deployable work is done on short lived branches
- Work is tracked as issues in the [GitHub project](https://github.com/users/pawelgrabacki/projects/20); branches and PRs are created from issues (`Closes #<issue>`)
- Jenkins checks `main` every 2 minutes and runs the pipeline only when `app/`, `tests/`, `requirements.txt`, `Dockerfile` or `Jenkinsfile` changes (docs-only commits don't trigger a build)

## Infrastructure
Both the Jenkins VM and the GKE cluster run in a dedicated **jenkins-gke-vpc** network (own subnet, firewall rules and IP ranges for pods/services) instead of the `default` network. Jenkins has no ports open to the internet: the admin reaches SSH and the Jenkins UI only through a Google IAP tunnel, and Jenkins polls GitHub for changes (GitHub can't reach it, so no webhook). The cluster is **GKE Standard** with a manually managed node pool. The Kubernetes `Service` of type `LoadBalancer` provisions a Google Cloud Load Balancer with an external IP that routes traffic from the internet to the app pods.

## Known limitations & next steps

| Limitation | Next step |
|---|---|
| App container runs as root on port 80 | non-root user, port 8080 |
| Dev tools (flake8, pytest) are installed into the production image | split into `requirements.txt` + `requirements-dev.txt` |
| Built images pile up on the Jenkins VM (20 GB disk) | `post { always { ... } }` in Jenkinsfile: remove local images after push |
| Every build adds an image to Artifact Registry | Artifact Registry cleanup policy: keep only the last N images |
| Default node pool with default Compute SA, 100 GB disk | separate node pool with own minimal SA |
| Jenkins SA has `container.developer` on the whole project | limit access to the app namespaces (Kubernetes RBAC) |
| Jenkins VM setup partly manual | startup script, Jenkins Configuration as Code |
| Single zone, single node, HTTP only | regional cluster, Ingress + TLS (out of scope for now) |


> **Note:** The current version deploys only to the **dev** environment (`flask-app-dev` namespace) with the Helm chart (`charts/flask-app` + `values-dev.yaml`); `--wait` makes the build fail if the new pods don't become ready. Next step: add **test** and **prod** environments with their own values files (dev → test → prod).


[LICENSE](LICENSE.md)
