**Work in progress**
# jenkins-gke-pipeline
 
A small Python/Flask web app with a full CI/CD pipeline. when code is pushed to `main`, Jenkins tests it, packages it as a Docker image, publishes the image to Docker Hub and deploys it to a Kubernetes cluster on Google Cloud (GKE). Jenkins itself runs in a Docker container on a Compute Engine VM.


 [jenkins-gke-pipeline github project](https://github.com/users/pawelgrabacki/projects/20)  
 [dockerhub repository](https://hub.docker.com/repository/docker/pawelgrabacki/jenkins-gke-pipeline/general)
 [devlog](https://your-devlog-url)
## Architecture
 
```mermaid
flowchart LR
    dev[git push] --> gh[GitHub]
    gh -- poll every 2 min --> jenkins
 
    subgraph vm[GCE VM: jenkins-vm]
        jenkins[Jenkins container]
    end
 
    jenkins -- lint, test, build --> img[(Docker image<br/>:BUILD_NUMBER)]
    img -- push --> hub[Docker Hub]
    jenkins -- kubectl apply -k --> gke
 
    subgraph gke[GKE Autopilot: demo-autopilot]
        svc[Service<br/>LoadBalancer :80] --> p1[pod]
        svc --> p2[pod]
        svc -.HPA 2-5.-> p3[pod]
    end
 
    hub -- pull --> gke
    user[Browser] --> svc
```
 
[Project progress and notes](https://your-devlog-url)
 