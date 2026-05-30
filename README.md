# Kubernetes Basic Concepts — Learning Project

A step-by-step guide to setting up and running Kubernetes locally on macOS.
We'll build this out incrementally as you progress.

---

## Progress Tracker

- [x] **Step 0** — Project setup & prerequisites
- [ ] **Step 1** — Install tools (Docker, kubectl, minikube)
- [ ] **Step 2** — Start your first cluster
- [ ] **Step 3** — Deploy a containerized app
- [ ] **Step 4** — Expose the app via a Service
- [ ] **Step 5** — Scale & update deployments
- [ ] **Step 6** — ConfigMaps & Secrets
- [ ] **Step 7** — Persistent storage
- [ ] **Step 8** — Ingress & networking

> 🗺️ **Visual overview:** see [`k8s/mindmap.md`](k8s/mindmap.md) for a Mermaid mind-map and a diagram of how everything fits together.

### Components covered so far

- [x] **Pod** — `k8s/workloads/pod.yml`
- [x] **ReplicaSet** — `k8s/workloads/replicaset.yml`
- [x] **Deployment** — `k8s/workloads/deployment.yml`
- [x] **Service** — `k8s/networking/service.yml`
- [x] **Namespace** — `k8s/config/namespace.yml`
- [ ] ConfigMap, Secret, Ingress, PV/PVC — added as we get there

---

## Step 0 — Prerequisites

Before anything else, make sure you have:

- macOS 12+ (Monterey or later recommended)
- Homebrew installed → [brew.sh](https://brew.sh)
- At least **8 GB RAM** free (minikube is hungry)
- Docker Desktop installed and running

---

## Step 1 — Install Tools

```bash
# Install kubectl (Kubernetes CLI)
brew install kubectl

# Install minikube (local K8s cluster)
brew install minikube

# Verify installs
kubectl version --client
minikube version
```

> We'll mark this done together once you've run these and confirmed the output.

---

## What's in this project

| File/Folder | Purpose |
|---|---|
| `README.md` | This guide — updated as you progress |
| `Dockerfile` | Sample app image we'll deploy to K8s |
| `app/` | Simple web app (added in Step 3) |
| `k8s/` | Kubernetes manifests, grouped by topic |
| [`k8s/workloads/`](k8s/workloads/README.md) | Pods, ReplicaSets, Deployments, Jobs |
| [`k8s/networking/`](k8s/networking/README.md) | Services, Ingress |
| [`k8s/config/`](k8s/config/README.md) | ConfigMaps, Secrets, Namespaces |
| [`k8s/storage/`](k8s/storage/README.md) | PersistentVolumes, PVCs |

> Each `k8s/*/README.md` is a **learning log** for that topic — concepts, key fields, and `kubectl` commands tried, added as we go.

---

*Updated incrementally — each step unlocked as you complete the previous one.*
