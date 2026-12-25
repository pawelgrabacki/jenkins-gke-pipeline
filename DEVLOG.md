 ## 26.12.2026

 Done:

 - Build number is now working correctly
 - Migration to Gunicorn instead of flask dev server
 - Added readiness/liveness probes on `/health` to the Helm chart and the k8s test manifest (#104)
 - flake8 `max-line-length` back to 120 (was 180 for a while), all lines fit
 - README: updated "Known limitations & next steps" (removed fixed items: dev server, probes, build number; added dev tools in prod image, Jenkins SA scope), switched to new architecture diagram `Architecture_04.svg`

Next:

- Deploy with Helm from Jenkins (`helm upgrade --install --set image.tag=$BUILD_NUMBER`) instead of raw manifest + `sed`
- Values per environment (dev/test/prod)
- Replace "Update #1..#12" list on the app page with build number / commit / environment

Screenshots:

Build #35 deployed to GKE - Jenkins stages + deploy log, app on the LoadBalancer IP, pods in `kubectl` and in Grafana:
![docs/52](docs/52.png)

Gunicorn - local test of the new image (`docker build` + `docker run`, `/health` in the browser):
![docs/51](docs/51.png)

Build number working - app page shows the same number as the Jenkins build (#33):
![docs/50](docs/50.png)


## 25.12.2026

Done:

- Created proper folder structure + files for HELM charts, templates, values
- Picked Grafana dashboard that will hopefully be used in this project [LINK](https://grafana.com/grafana/dashboards/15758-kubernetes-views-namespaces/)  id: `15758`
- Filled in Helm chart for flask-app (Chart.yaml, templates with values), checked it with `helm template`
- Moved monitoring to `infra/monitoring/` + added `install.sh` / `uninstall.sh` (kube-prometheus-stack with Helm, separate `monitoring` namespace, not part of the pipeline)
- First test of monitoring on GKE - Prometheus, Grafana, Alertmanager, node-exporter and kube-state-metrics all running on one node
- Prometheus targets are UP, Grafana opened with `kubectl port-forward` (no IAP needed for this)
- Deployed flask-app pod manually to `flask-app-dev` and watched it in Grafana (Namespace (Pods) dashboard shows its CPU and memory)
- Found: my own dashboard JSON files are not loaded automatically

Next:

- Swap Flask dev server to gunicorn
- Found: page shows `Jenkins Build Number: unknown` - BUILD_NUMBER is not passed into the container yet (next fix)
- Helm chart for dev/test/prod
- Values per environment (dev/test/prod)
- Load my dashboards from the repo + set Kubernetes Views as home dashboard

Screenshots:

Grafana - manually deployed flask-app pod in `flask-app-dev`:
![docs/49](docs/49.png)

Prometheus targets (all UP):
![docs/47](docs/47.png)

Grafana - cluster resources:
![docs/48](docs/48.png)

![docs/46](docs/46.png)


## 23.12.2026

Done:

- Cleaned up GitHub branches, deleted old merged ones, kept only `main` and `dev`
- Reworked README: links, tech stack table, pipeline section, workflow (GitHub Flow + issues), updated note on environments
- New architecture diagram (SVG) matching the real setup - `set image` deploy, `app-images/flask-app`, 3 pods in `flask-app-dev`, no HPA (mermaind graph does not work in github moblie app)
- Fixed README inconsistencies (path filter that triggers builds, IAM in Terraform, Jenkins VM created with gcloud script)
- Numbered Terraform files in dependency order for readability (`0-providers.tf` ... `5-iam.tf`) - Terraform itself ignores file order
- Added (and made them executable)`jenkins-vm-start.sh` and `jenkins-vm-stop.sh` to stop Jenkins VM when not in use and save costs
- Fixed `jenkins-vm-create.sh` - now attaches `jenkins-sa` (cloud-platform scope), same as the running VM
- Checked `jenkins-sa` roles: `artifactregistry.writer` only on `app-images` repo, `container.developer` on project
- Migrate terraform.tfstate to gcs bucket


Next:
- Swap Flask dev server to gunicorn
- Helm chart for dev/test/prod, then monitoring (Prometheus + Grafana with Helm)
- Found: page shows `Jenkins Build Number: unknown` - BUILD_NUMBER is not passed into the container yet (next fix)

Screenshots


Current:
![docs/Architecture_03](docs/Architecture_03.svg)
Planned:
![docs/Architecture_03](docs/Architecture_04.svg)

Terraform state migration to GCS:
![docs/45](docs/45.png)
![docs/44](docs/44.png)
![docs/43](docs/43.png)
![docs/42](docs/42.png)

## 21.12.2026

Done:

- Added Deploy stage to Jenkinsfile  (`get-credentials`, `kubectl set image`, `kubectl rollout status`)
- Moved `IMAGE` variable to pipeline level so Push and Deploy use the same image
- Gave `jenkins-sa` `roles/container.developer` in Terraform so Jenkins can deploy to GKE
- Added gcloud, kubectl and gke-gcloud-auth-plugin to Jenkins image, rebuilt it on the VM
- Applied flask-app manifest once by hand - `set image` only updates an existing Deployment
- Some builds failed on the way (Deploy before tools/role were ready, Lint on whitespace in main.py) - fixed
- Started working with PRs: changes on `dev` branch, merged to `main` via pull request
- First full CI/CD run: merge to main -> lint, test, build, push, deploy - build #24 rolled out `flask-app:24` to GKE
- Recorded end-to-end demo (change on dev -> PR merge -> Jenkins pipeline -> deploy to GKE): [YouTube](https://www.youtube.com/watch?v=geyLtb3bk0M)

Next:

- Passing `BUILD_NUMBER` into the image (page shows `Jenkins Build Number: unknown`)
- README update

Screenshots

![docs/41](docs/41.png)
![docs/40](docs/40.png)

## 20.12.2026

Done:

- Added Build stage to Jenkinsfile (`docker build`, image tagged with Jenkins build number)
- Added docker-cli to Jenkins image, Jenkins uses VM's Docker through mounted socket (Docker-outside-of-Docker)
- Created `jenkins-sa` service account in Terraform with `artifactregistry.writer` role only on app-images repo
- Attached `jenkins-sa` to Jenkins VM (`cloud-platform` scope)
- Added Push stage - Jenkins logs in to Artifact Registry with token from VM metadata server (no keys stored)
- Build failed twice: missing `}` after Build stage, then `docker: not found` (old Jenkins image) - fixed both
- First green build with Build + Push - image `flask-app:15` pushed to Artifact Registry by Jenkins

Next:

- Deploy stage to GKE (`kubectl set image` + `rollout status`)
- Adding gcloud and kubectl to Jenkins image

Screenshots

![docs/39](docs/39.png)
![docs/38](docs/38.png)
![docs/37](docs/37.png)
![docs/36](docs/36.png)
![docs/35](docs/35.png)

## 19.12.2026

Done:

- Wrote k8s manifest for flask-app: namespaces dev/test/prod, Deployment (3 replicas) + LoadBalancer Service in flask-app-dev
- Checked manifest with `kubectl apply --dry-run` - fixed wrong apiVersion for Deployment (`v1` -> `apps/v1`)
- Added .dockerignore and changed Dockerfile to copy only app code (requirements first for layer caching)
- Built flask-app image in WSL and pushed it to Artifact Registry manually (test)
- Deployed flask-app to GKE - pods running but page not loading
- Found port mismatch: Service sent traffic to port 5000, Flask listens on 80 - fixed ports
- Flask app reachable through the load balancer (curl + browser) - [Video](https://www.youtube.com/watch?v=MMKI2-7lsXU)

Next:

- Jenkins Build stage (docker build) and Push to Artifact Registry

Screenshots

![docs/34](docs/34.png)
![docs/33](docs/33.png)
![docs/32](docs/32.png)
![docs/31](docs/31.png)
![docs/30](docs/30.png)
![docs/29](docs/29.png)

## 18.12.2026

Done:

- Switched Jenkins job to "Pipeline script from SCM" (Jenkinsfile from repo)
- First build failed - no python3 in Jenkins container
- Rebuilt Jenkins image with Python and replaced the container (data kept in volume)
- First green build: Setup, Lint, Test
- Builds now start automatically after push (pollSCM)
- Limited polling to app related paths (app, tests, requirements, Dockerfile, Jenkinsfile)

Next:

- k8s manifest for flask-app (namespaces, Deployment, Service)

Screenshots

![docs/28](docs/28.png)
![docs/27](docs/27.png)
![docs/26](docs/26.png)
![docs/25](docs/25.png)
![docs/24](docs/24.png)

## 17.12.2026

Done:

- Created custom nginx image (Dockerfile + index.html) in k8s/nginx-test
- Checked Dockerfile with hadolint
- Built image locally and pushed it to Artifact Registry
- Recreated GKE cluster with terraform
- Wrote k8s manifest: Deployment with 3 replicas + LoadBalancer Service
- Deployed it with `kubectl apply`, all 3 pods running
- Opened the page in browser via external IP

Next:

- Running Jenkinsfile from repo (Pipeline script from SCM)
- Python in Jenkins image for lint and tests

Screenshots

![docs/23](docs/23.png)
![docs/22](docs/22.png)
![docs/21](docs/21.png)

## 16.12.2026

Done:

- Defined zonal GKE Standard cluster in Terraform, in project VPC
- Added subnet IP ranges for pods and services (VPC-native)
- Created cluster with `terraform apply -target`
- Connected kubectl via `get-credentials`, node `Ready`
- Created simple hello world pod with nginx image for test
- Node SSH blocked by firewall (by design), use kubectl instead
- Destroyed cluster at the end with `terraform destroy -target` (to save costs)

Next:

- Custom nginx image + Deployment with 3 replicas on GKE

![docs/20](docs/20.png)
![docs/19](docs/19.png)
![docs/18](docs/18.png)

## 15.12.2026

Done:

- Prepared minimal jenkinsfile with stages lint, test setup lint test (polling evry 2 min for now)
- Created Jenkinsfile with Setup (Python virtualenv), Lint (flake8) and Test (pytest) stages
- Provisioned artifact registry via TF(terraform plan then apply)

Next:

- GKE Standard cluster in Terraform


![docs/17](docs/17.png)
![docs/16](docs/16.png)

## 14.12.2026

Done:

- Added test directory
- Added test for the health check endpoint
- Run tests+linter  locally
- Fixed listed linter errors

Next:

- Jenkinsfile with lint + test stages
- Artifact Registry in Terraform

![docs/15](docs/15.png)
![docs/14](docs/14.png)

## 12.12.2026

Done:

- Provisioned custom VPC, subnet and firewall rule in vpc.tf
- Moved jenkins-vm to the correct VPC (jenkins-gke-vpc)
- Switched Jenkins access to Google IAP tunnel instead of allowing my public IP in the firewall (my IP is dynamic). Firewall now allows ports 22 and 8080 only from IAP range 35.235.240.0/20, so Jenkins has no ports open to the internet and access is controlled by my Google account (IAM)
- Provisioned test storage bucket to see if everything works correctly with GCP and destroyed it
- Added .terraform/ and *.exe to .gitignore (GitHub rejected the push because of the 125 MB Terraform provider binary) and removed the binary from git history

Next:

- Tests (pytest) + linter (flake8) for the app

![docs/13](docs/13.png) 
![docs/12](docs/12.png) 
![docs/11](docs/11.png) 

## 11.12.2026

Done:

- Service account setup for terraform (gcp console/ui)
- Provisioned service account for jenkins in iam.tf

Next:

- Custom VPC, subnet and firewall in Terraform

![docs/10](docs/10.png) 


## 08.12.2026

Done:

- Created terraform.tfvars (it's in .gitignore, so it won't appear in the repo)
- Enabled/checked IAM, Compute Engine and Cloud Storage APIs
- Authenticated Terraform with GCP via gcloud auth application-default login
- Created variables.tf
- Created *.tf files
- Added .gitignore (TF credentials)
- Folder structure fix

Next:

- Service accounts for Terraform and Jenkins

![docs/09](docs/09.png)

## 06.12.2026

Done:

- Installation of default plugins
- Admin & password setup
- Project setup (single pipeline)
- Changed language to English via "Locale" plugin  

Next:

- Terraform setup for GCP

![docs/08](docs/08.png) 
![docs/07](docs/07.png)  


## 05.12.2026

Done:

- Set up gcloud CLI on my PC (for future SSH access to Jenkins web UI)
- Created VM (Compute Engine) via prepared script
- Set up the VM: installed Docker + Git and cloned the repo there
- Connected to the VM via PuTTY (SSH)
- Ran nginx Docker container for a while with configured ports to test if the website appears in the browser  
- Created custom Jenkins image from Dockerfile 
- Started container based on that image with volume setup (website is visible via SSH tunnel, no open ports)
- Logged in to Jenkins with the initial password taken from docker logs [video](https://www.youtube.com/watch?v=aCOH61b1bps)

Next:

- Jenkins first setup (plugins, admin user, pipeline project)

![docs/06](docs/06.png) 
![docs/05](docs/05.png)  
![docs/04](docs/04.png)

## 04.12.2026

Done:

- Fixed *.sh script for VM (Compute Engine instance)
- Set correct permissions for it to execute (chmod +x jenkins-vm-create.sh)
- Initially tested if it's working (Compute Engine instance showed up in GCP Compute Engine view)
- Created basic Dockerfile for future containerised Jenkins installation
- Changed scope of project a bit

Next:

- Running Jenkins in Docker on the VM

![docs/03](docs/03.png)  


## 02.12.2026

Done:

- Did initial setup of infra scripts (placed them in folders)
- Chose correct project, cloned this repo in GCP Cloud Shell
- Created sh script that starts e2-small instance and tested it initially

Next:

- Fixing VM script, Dockerfile for Jenkins

![docs/01](docs/01.png)

## 01.12.2026

Done:

- Changed direction of project a bit
- Adjusted project folder structure and files/organised repo
- Created GitHub project with issues
- Updated main.py
- Created GCP project (same name as repo)

Next:

- Script to create Jenkins VM on Compute Engine
