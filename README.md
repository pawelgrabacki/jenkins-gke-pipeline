# jenkins-gke-pipeline

A small Python/Flask web app with a full CI/CD pipeline. When code is pushed to `main`, Jenkins tests it, packages it as a Docker image, publishes the image to Google Artifact Registry and deploys it to a Kubernetes cluster on Google Cloud (GKE). Jenkins itself runs in a Docker container on a Compute Engine VM.

- [Devlog](DEVLOG.md)
- [Demo video: end-to-end CI/CD run (PR merge -> deploy to GKE)](https://www.youtube.com/watch?v=geyLtb3bk0M)
- [jenkins-gke-pipeline GitHub project](https://github.com/users/pawelgrabacki/projects/20)  

## Progress

- [x] VPC, subnet, firewall (Terraform)
- [x] Jenkins in Docker on GCE, access via IAP
- [x] Tests (pytest) + lint (flake8)
- [x] Artifact Registry
- [x] GKE Standard cluster (Terraform, VPC-native)
- [x] Jenkinsfile: lint, test (runs automatically on push)
- [x] Jenkinsfile: build, push image to Artifact Registry
- [x] Jenkinsfile: deploy to GKE (`kubectl set image` + `rollout status`)
- [ ] Environments: dev / test / prod (namespaces + Kustomize, manual approval for prod)
- [ ] Monitoring: uptime check on /health, dashboards and alerts
 
## Architecture Plan
 
```mermaid
flowchart LR
    dev[git push] --> gh[GitHub]
    jenkins -- "polls every 2 min<br/>(outbound)" --> gh
    admin[Admin PC] -- "IAP tunnel<br/>SSH :22, Jenkins UI :8080" --> jenkins

    subgraph gcp[GCP project: jenkins-gke-pipeline]
        subgraph vpc["VPC: jenkins-gke-vpc<br/>subnet: jenkins-gke-vpc-subnet 10.10.0.0/24"]
            subgraph vm["GCE VM: jenkins-vm (tag: jenkins)"]
                jenkins[Jenkins container]
            end

            subgraph gke["GKE Standard (zonal, europe-central2-a)"]
                subgraph pool[Node pool]
                    svc[Service<br/>type: LoadBalancer] --> p1[pod]
                    svc --> p2[pod]
                    svc -.HPA 2-5.-> p3[pod]
                end
            end
        end

        ar[(Google Artifact Registry<br/>europe-central2-docker.pkg.dev<br/>/jenkins-gke-pipeline/REPO/app)]
    end
 
    jenkins -- lint, test, build --> img[Docker image<br/>:BUILD_NUMBER]
    img -- "docker push<br/>(VM service account,<br/>artifactregistry.writer)" --> ar
    jenkins -- kubectl apply -k --> gke
    ar -- "pull<br/>(node service account,<br/>artifactregistry.reader)" --> gke

    user[Browser] -- HTTP :80 --> lb[Google Cloud<br/>Load Balancer<br/>external IP]
    lb --> svc
```

## Repository structure

```
app/                Flask application (main.py)
tests/              pytest tests
infra/gke/          Terraform: VPC, firewall, GKE cluster, Artifact Registry
infra/jenkins/      Jenkins image (Dockerfile) + VM setup script
k8s/flask-app/      Kubernetes manifests for the app (namespaces, Deployment, Service)
k8s/nginx-test/     Test deployment used to try out GKE before the real app
monitoring/         Prometheus / Grafana config (planned)
docs/               Screenshots for the devlog
Dockerfile          App image
Jenkinsfile         CI/CD pipeline
requirements.txt    Python dependencies
```

Both the Jenkins VM and the GKE cluster run in a dedicated **jenkins-gke-vpc** network (own subnet, firewall rules and IP ranges for pods/services) instead of the `default` network. Jenkins has no ports open to the internet: the admin reaches SSH and the Jenkins UI only through a Google IAP tunnel, and Jenkins polls GitHub for changes (GitHub can't reach it, so no webhook). The cluster is **GKE Standard** with a manually managed node pool. The Kubernetes `Service` of type `LoadBalancer` provisions a Google Cloud Load Balancer with an external IP that routes traffic from the internet to the app pods.

> **Note:** The first version deploys only to a **dev** environment. Separate **test** and **prod** environments are planned once the dev pipeline works end to end.


[LICENSE](LICENSE.md)