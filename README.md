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

## Links

- [Devlog](DEVLOG.md)
- [Demo video #2: Helm deploy to GKE + live monitoring (Prometheus/Grafana)](https://www.youtube.com/watch?v=-w10LY3JEBU)
- [Demo video #1: end-to-end CI/CD run (PR merge -> deploy to GKE with kubectl)](https://www.youtube.com/watch?v=geyLtb3bk0M)
- [Jenkins-gke-pipeline GitHub project](https://github.com/users/pawelgrabacki/projects/20)  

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
| Planned | Helm, Prometheus, Grafana |

## Progress

- [x] VPC, subnet, firewall, IAM (Terraform); Jenkins VM created with a gcloud script
- [x] Jenkins in Docker on GCE, access via IAP
- [x] Tests (pytest) + lint (flake8)
- [x] Artifact Registry
- [x] GKE Standard cluster (Terraform, VPC-native)
- [x] Jenkinsfile: lint, test (runs automatically on push)
- [x] Jenkinsfile: build, push image to Artifact Registry
- [x] Jenkinsfile: deploy to GKE dev namespace (`kubectl set image` + `rollout status`)
- [ ] Environments: dev / test / prod (Deployment will be done with Helm)
- [ ] Monitoring: uptime check on /health, dashboards and alerts (will be done with Helm)
 
## Architecture (Planned)
 
![Jenkins to GKE pipeline](docs/Architecture_04.svg)

## Repository structure

```
app/                Flask application (main.py)
tests/              pytest tests
infra/bootstrap/    One-time bootstrap: GCS bucket for Terraform state
infra/terraform/    Terraform: VPC, firewall, GKE cluster, Artifact Registry, IAM
infra/jenkins/      Jenkins image (Dockerfile) + VM create/start/stop scripts
k8s/flask-app/      (Test) Raw manifests will be replaced by charts/flask-app 
k8s/nginx-test/     Test deployment used to try out GKE before the real app
charts/flask-app/   Helm chart for the app (values per environment: dev/test/prod)
scripts/            Pipeline helper scripts (planned: deploy.sh wrapping helm upgrade)
monitoring/         Prometheus / Grafana config (planned, installed with Helm)
docs/               Screenshots, documentation
Dockerfile          App image
Jenkinsfile         CI/CD pipeline
requirements.txt    Python dependencies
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
| Deploy uses raw manifest + `sed` to swap the image tag; Helm chart exists but isn't used by the pipeline yet | `helm upgrade --install` with `--set image.tag=$BUILD_NUMBER` |
| Dev tools (flake8, pytest) are installed into the production image | split into `requirements.txt` + `requirements-dev.txt` |
| Built images pile up on the Jenkins VM (20 GB disk) | `post { always { ... } }` in Jenkinsfile: remove local images after push |
| Every build adds an image to Artifact Registry | Artifact Registry cleanup policy: keep only the last N images |
| Default node pool with default Compute SA, 100 GB disk | separate node pool with own minimal SA |
| Jenkins SA has `container.developer` on the whole project | limit access to the app namespaces (Kubernetes RBAC) |
| Jenkins VM setup partly manual | startup script, Jenkins Configuration as Code |
| Single zone, single node, HTTP only | regional cluster, Ingress + TLS (out of scope for now) |


> **Note:** The current version deploys only to the **dev** environment (`flask-app-dev` namespace) with `kubectl apply` + `rollout status`. Next step: move deployments to the Helm chart and add **test** and **prod** environments (dev → test → prod).


[LICENSE](LICENSE.md)
