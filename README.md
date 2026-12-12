**Work in progress**
# jenkins-gke-pipeline
 
A small Python/Flask web app with a full CI/CD pipeline. When code is pushed to `main`, Jenkins tests it, packages it as a Docker image, publishes the image to Google Artifact Registry and deploys it to a Kubernetes cluster on Google Cloud (GKE). Jenkins itself runs in a Docker container on a Compute Engine VM.

- [Devlog](DEVLOG.md)
- [jenkins-gke-pipeline GitHub project](https://github.com/users/pawelgrabacki/projects/20)  
- [Docker Hub](https://hub.docker.com/r/pawelgrabacki/jenkins-gke-pipeline) (replaced by Google Artifact Registry)


 
## Architecture Plan
 
```mermaid
flowchart LR
    dev[git push] --> gh[GitHub]
    gh -- poll every 2 min --> jenkins
 
    subgraph gcp[GCP project: jenkins-gke-pipeline]
        subgraph vpc[jenkins-gke-pipeline-vpc]
            subgraph vm[GCE VM: jenkins-vm]
                jenkins[Jenkins container]
            end

            subgraph gke[GKE Autopilot: demo-autopilot]
                svc[Service<br/>type: LoadBalancer] --> p1[pod]
                svc --> p2[pod]
                svc -.HPA 2-5.-> p3[pod]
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

Both the Jenkins VM and the GKE cluster run in a dedicated **jenkins-gke-pipeline-vpc** network (own subnets, firewall rules and IP ranges for pods/services) instead of the `default` network. The Kubernetes `Service` of type `LoadBalancer` provisions a Google Cloud Load Balancer with an external IP that routes traffic from the internet to the app pods.

> **Note:** The first version deploys only to a **dev** environment. Separate **test** and **prod** environments are planned once the dev pipeline works end to end.


[LICENSE](LICENSE.md)