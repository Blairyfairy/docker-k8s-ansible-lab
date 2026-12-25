# Container & Automation Lab

A compact hands-on lab demonstrating practical container operations, Kubernetes basics, Ansible automation, and container lifecycle monitoring.

## What this repo demonstrates

- Building and running a small Docker image
- Inspecting containers, logs, processes, environment, ports, and resource usage
- Troubleshooting a deliberately broken container
- Running a workload in Kubernetes and inspecting pods/logs
- Basic Kubernetes deployment and service concepts
- Ansible variables, facts, registers, conditionals, loops, handlers, and idempotent tasks
- Ansible `register` data inspection and structured variable access
- Low-level Linux/container inspection from automation
- Watchtower-based image update automation

## Repository layout

```text
.
├── ansible/
│   ├── inventory.ini
│   ├── site.yml
│   └── templates/
│       └── container-report.j2
├── docker/
│   ├── Dockerfile
│   ├── app.py
│   └── requirements.txt
├── kubernetes/
│   ├── deployment.yaml
│   └── service.yaml
├── scripts/
│   ├── docker-inspect.sh
│   └── troubleshoot.sh
├── watchtower/
│   └── docker-compose.yml
└── .gitignore
```

## Prerequisites

- Docker
- Docker Compose
- Kubernetes cluster such as Docker Desktop Kubernetes, kind, minikube, or k3d
- kubectl
- Ansible

## 1. Build and run the container

```bash
cd docker
docker build -t container-automation-lab:1.0 .
docker run -d --name container-automation-lab -p 8080:8080 container-automation-lab:1.0
```

Verify:

```bash
curl http://localhost:8080
docker ps
docker logs container-automation-lab
```

Inspect:

```bash
../scripts/docker-inspect.sh container-automation-lab
```

## 2. Container troubleshooting exercise

Run:

```bash
../scripts/troubleshoot.sh
```

The script demonstrates a basic troubleshooting workflow:

1. Check container state.
2. Inspect logs.
3. Inspect the process list.
4. Inspect environment and mounts.
5. Inspect network configuration.
6. Review the container's exit state.

The script creates and removes its own intentionally failing container.

## 3. Kubernetes

From the repository root:

```bash
kubectl apply -f kubernetes/deployment.yaml
kubectl apply -f kubernetes/service.yaml
```

Inspect the workload:

```bash
kubectl get pods -o wide
kubectl get deployment
kubectl get service
kubectl logs deployment/container-automation-lab
kubectl describe pod -l app=container-automation-lab
```

Port-forward for local testing:

```bash
kubectl port-forward service/container-automation-lab 8080:80
```

Then:

```bash
curl http://localhost:8080
```

## 4. Ansible

The playbook uses a local inventory so the lab can run without remote infrastructure.

Run:

```bash
ansible-playbook -i ansible/inventory.ini ansible/site.yml
```

The playbook demonstrates:

- facts gathering
- variables
- `register`
- conditionals
- loops
- handlers
- template rendering
- shell/command execution with captured results
- structured access to registered output
- basic low-level host/container inspection

The generated report is written to:

```text
/tmp/container-automation-report.txt
```

## 5. Watchtower

Watchtower can monitor running Docker containers and automatically replace them when a newer image is available.

Start the monitoring service:

```bash
cd watchtower
docker compose up -d
```

View its logs:

```bash
docker compose logs -f watchtower
```

The example uses a deliberately explicit container label so only containers opting into Watchtower are monitored.

For production environments, image update automation should be paired with controlled image promotion, immutable tags/digests, health checks, rollback procedures, and appropriate registry authentication.

## Suggested interview walkthrough

A useful demonstration flow is:

```text
Docker image
   ↓
Running container
   ↓
logs / inspect / processes
   ↓
Kubernetes deployment
   ↓
pod logs / describe / service
   ↓
Ansible automation
   ↓
registered command output
   ↓
Watchtower lifecycle automation
```

The goal is to show operational understanding rather than simply knowing individual commands.
