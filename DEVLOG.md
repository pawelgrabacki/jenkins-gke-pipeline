## 06.12.2026
- Rethinked architecture and updated its chart (Added loadbalancer)
- Changed artifact registry that will be using to Google ones (Artifact Registry)
- Instalation default of default plugins
- Admin & password setup
- Project setup (single pipeline)
- Changed language to english via "Locale" plugin  

![alt text](docs/08.png) 
![alt text](docs/07.png)  


## 05.12.2026
- Did gcloud cli setup on my pc (for future ssh jenkins web ui access)
- Created vm (compute ingine) via prepared script
- Did setup of  vm isntalled docker + git  and cloned repo there
- connected to  vm via putty (ssh)
- Run nginx docker container for while with configured ports to test if website will appear  in browser  
- Created custom image with jenkins form dockerfile 
- Started container based on that image  with volume setup(website is visible via ssh tunnel) no open ports
- Logged to jenkins via initial password that i took from docker logs [video](https://www.youtube.com/watch?v=aCOH61b1bps)

![alt text](docs/06.png) 
![alt text](docs/05.png)  
![alt text](docs/04.png)

## 04.12.2026
- Fixed *.sh script for Vm (compute engine instance)
- Created correct permission for it to execute (chmod +x jenkins-vm-create.sh)
- Initially tested if its working (compute engine instance showed up in GCP compute engine view)
- Created basic docker file for future contenerised jenkins instalation
- Changed scope of project a bit

![alt text](docs/03.png)  


## 02.12.2026
- Did  initial setup of infra scripts (placed them in folders)
- Choose correct project, Cloned this repo on Cloud shell GCP.
- Created sh script that starts e2-small instance and tested it initially

![alt text](docs/01.png)

## 01.12.2026
- Changed direction of project a bit
- Adjusted project folder structure and files/organised repo
- Created github project with issues
- Updated main.py
- Created GCP project (same name as repo)
- Created Dockerhub Repo (same name)  

![alt text](docs/02.png)