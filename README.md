# 🐳 Docker + ☸️ Kubernetes Demo

A beginner-friendly, end-to-end example: a tiny **Python Flask** web app that is
**packaged with Docker** and **deployed on Kubernetes** with 3 replicas, a Service,
self-healing and scaling.

Each response shows the name of the container that served it, so you can **see**
Kubernetes spread requests across pods.

```
Hello from Docker! I am running in container: hello-app-7d9f8c6b5-abcde
```

---

## 📌 What this project demonstrates

| Concept | Where |
|---|---|
| Containerizing a Python app | `Dockerfile` |
| Building and running an image | `docker build`, `docker run` |
| Port mapping (laptop ↔ container) | `-p 5000:5000` |
| Kubernetes Deployment with 3 replicas | `k8s.yaml` (Deployment) |
| Load-balancing across pods | `k8s.yaml` (Service, NodePort) |
| Self-healing | delete a pod → Kubernetes recreates it |
| Scaling | `kubectl scale --replicas=5` |

## 🏗️ Architecture

```mermaid
flowchart LR
    A[app.py + requirements.txt] -->|docker build| B[Image: hello-app:v1]
    B -->|docker run| C[One container on port 5000]
    B -->|kubectl apply -f k8s.yaml| D[Deployment: 3 pods]
    D --> E[Service: hello-service]
    E -->|port-forward / NodePort| F[Browser]
```

> **Docker** = the box (packages the app with everything it needs).
> **Kubernetes** = the boss of the boxes (runs many copies, restarts failures, scales).

---

## 📁 Project structure

```
docker-demo/
├── app.py             # Flask web app (returns the container's hostname)
├── requirements.txt   # Python dependencies (flask)
├── Dockerfile         # Recipe to build the container image
├── k8s.yaml           # Kubernetes Deployment (3 replicas) + Service
├── README.md
└── LICENSE
```

## ✅ Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (Windows, macOS or Linux)
- Kubernetes enabled in Docker Desktop: **Settings → Kubernetes → Enable Kubernetes**
- `kubectl` (included with Docker Desktop)

Check your setup:

```bash
docker --version
kubectl get nodes        # should show docker-desktop   Ready
```

---

## 🚀 Part 1: Run with Docker

```bash
# 1. Build the image (don't forget the dot at the end)
docker build -t hello-app:v1 .

# 2. Run a container: laptop port 5000 -> container port 5000
docker run -d -p 5000:5000 --name myapp hello-app:v1
```

Open **http://localhost:5000** 🎉

| Command | What it does |
|---|---|
| `docker images` | List images |
| `docker ps` | List running containers |
| `docker logs myapp` | Show the app's logs |
| `docker stop myapp` | Stop the container |
| `docker rm myapp` | Delete the container |

---

## ☸️ Part 2: Deploy on Kubernetes

```bash
# 1. Deploy (uses the local image hello-app:v1 built above)
kubectl apply -f k8s.yaml

# 2. Watch 3 pods start
kubectl get pods

# 3. Open the app
kubectl port-forward svc/hello-service 8080:80
```

Open **http://localhost:8080** and refresh a few times.

### 🩹 Self-healing

```bash
kubectl delete pod <pod-name>
kubectl get pods          # a new pod is created automatically
```

### 📈 Scaling

```bash
kubectl scale deployment hello-app --replicas=5
kubectl get pods          # now 5 pods
```

### 🔍 Inspect

```bash
kubectl get deployment,svc
kubectl describe deployment hello-app
kubectl logs deployment/hello-app
```

---

## 🧹 Clean up

```bash
kubectl delete -f k8s.yaml
docker rm -f myapp
docker rmi hello-app:v1
```

---

## 🛠️ Troubleshooting

| Problem | Fix |
|---|---|
| `failed to read dockerfile` | The file must be named exactly `Dockerfile` (no `.txt`) and you must be in the project folder |
| `port is already allocated` | Use another port: `-p 5001:5000`, then open `localhost:5001` |
| `container name "/myapp" is already in use` | `docker rm -f myapp`, then run again |
| Pod status `ErrImageNeverPull` | Build the image first: `docker build -t hello-app:v1 .` |
| `kubectl` tries `localhost:8080` and fails | Kubernetes isn't running: enable it in Docker Desktop and wait until it shows **Running** |
| Browser can't reach the NodePort | Use `kubectl port-forward svc/hello-service 8080:80` instead |

---

## 📚 What I learned

- The difference between a **Dockerfile** (recipe), an **image** (packaged app) and a **container** (running app)
- How Kubernetes keeps the **desired state** (3 replicas) and recovers from failures automatically
- How a **Service** gives one stable address in front of many pods

## 🔭 Next steps

- Push the image to Docker Hub and remove `imagePullPolicy: Never`
- Add readiness and liveness probes
- Add a `HorizontalPodAutoscaler`
- Use a `ConfigMap` for settings

## 📄 License

MIT. See [LICENSE](LICENSE).
