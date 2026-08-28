# DevOps Hands-On — My Learning Lab 🛠️

Repo where I get my hands dirty with the actual DevOps toolchain —
one folder per topic, everything runnable locally.

## The roadmap I'm following

```
Linux → Bash → Git → Docker → CI/CD → Terraform → Ansible → Monitoring → K8s
  ✅      ✅      ✅       ✅        ✅        ✅         ✅         ✅        🔜
```

## What's inside

| Folder | Topic | What I practiced |
|--------|-------|------------------|
| [01-linux](01-linux/) | Linux basics | the commands you live in: files, permissions, processes, pipes |
| [02-bash-scripts](02-bash-scripts/) | Bash scripting | 3 real utility scripts (`set -euo pipefail`, usage/help, dry-run) |
| [03-git](03-git/) | Git | everyday workflow, branching, undo recipes |
| [04-docker](04-docker/) | Docker & Compose | Flask + Redis + nginx stack, custom image, volumes, networking |
| [05-terraform](05-terraform/) | Terraform | S3 + EC2 as code: init / plan / apply |
| [06-ansible](06-ansible/) | Ansible | playbook installing nginx & docker on servers |
| [07-monitoring](07-monitoring/) | Monitoring | Prometheus + Grafana + node-exporter stack |

## Quick start (my machine setup)

```bash
# Linux basics — just read + try the cheatsheet
$EDITOR 01-linux/linux-cheatsheet.md

# Bash scripts
bash 02-bash-scripts/system_info.sh

# Docker stack (needs Docker installed)
cd 04-docker && docker compose up -d
curl http://localhost:8080/          # hit it through nginx
docker compose logs -f web

# Monitoring stack
cd 07-monitoring && docker compose up -d
# Grafana: http://localhost:3000  (admin/admin)

# Terraform (needs AWS credentials)
cd 05-terraform && terraform init && terraform plan

# Ansible
cd 06-ansible && ansible-playbook -i inventory.ini playbook.yml --check
```

## Tools on my laptop

- Ubuntu (WSL2 on Windows also works)
- Docker Engine + Compose plugin
- Terraform, Ansible
- VS Code + Git

## Next up

- [ ] Kubernetes (minikube) — deploy the same app as a Deployment + Service
- [ ] Write a GitHub Actions pipeline that builds & pushes the Docker image
- [ ] Cloud: one AWS free-tier project end to end
