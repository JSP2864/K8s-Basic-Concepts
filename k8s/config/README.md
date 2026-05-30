# Config — Learning Notes

Components that **inject configuration and secrets** into workloads, and
**isolate** resources within the cluster.

| File | Component | Status |
|---|---|---|
| `namespace.yml` | Namespace | ⏳ in progress |
| _(coming)_ | ConfigMap | ⬜ |
| _(coming)_ | Secret | ⬜ |
| _(coming)_ | ServiceAccount | ⬜ |

---

## Namespace

A **virtual cluster inside your cluster**. A scope for names, RBAC, and quotas.

> **Why you need it:** without namespaces everything piles into `default`. Namespaces let you separate dev/staging/prod, give different teams their own sandbox, scope permissions, and delete an entire environment with one command.

**What it does**

- **Name scope** — `learn-app-deploy` in `dev` and `learn-app-deploy` in `prod` are two different objects. Names only need to be unique *within* a namespace.
- **RBAC boundary** — you can grant a user/team access to one namespace only.
- **Quota boundary** — `ResourceQuota` can cap CPU, memory, or object counts per namespace.
- **Tidy cleanup** — `kubectl delete ns dev` deletes every Deployment, Pod, Service, ConfigMap, etc. inside it.

**What it does NOT do**

- **Not a network boundary.** By default, Pods in any namespace can reach Pods in any other. If you want isolation, that's `NetworkPolicy` (later).
- **Doesn't contain cluster-scoped objects.** Nodes, PersistentVolumes, StorageClasses, ClusterRoles live *outside* namespaces.

### Cross-namespace DNS

A Service's DNS name includes its namespace:

```
<service>.<namespace>.svc.cluster.local
```

From the same namespace, the short form works:

```bash
curl http://learn-app-svc        # works inside the same ns
curl http://learn-app-svc.learn.svc.cluster.local   # works from anywhere
```

**Commands to try**

```bash
kubectl apply -f namespace.yml
kubectl get ns                                   # list all namespaces

# Deploy something INTO this namespace:
kubectl apply -f ../workloads/deployment.yml -n learn
kubectl get pods -n learn                        # only the learn ns
kubectl get pods --all-namespaces                # everywhere

# Stop typing -n every time — set the current context's namespace:
kubectl config set-context --current --namespace=learn
kubectl config view --minify | grep namespace    # confirm

# Switch back to default:
kubectl config set-context --current --namespace=default

# Nuke an entire environment in one shot:
kubectl delete ns learn
```

### Q: Is `kubectl apply -f namespace.yml` mandatory?

**Yes — if any other manifest you're applying references `namespace: learn`, that namespace must already exist.** Otherwise the apply fails with:

```
Error from server (NotFound): namespaces "learn" not found
```

You have four ways to handle it:

| Option | When to use |
|---|---|
| **1. Apply `namespace.yml` first** *(what we do)* | Explicit, version-controlled, mirrors real workflows. Best for learning. |
| **2. `kubectl create namespace learn`** (one-liner) | Quick, imperative, no manifest required. Fine for throwaway clusters. |
| **3. Bundle into one apply** — `kubectl apply -f k8s/config/ -f k8s/workloads/` | K8s creates the Namespace before the Deployment within a single call. Good for multi-resource bundles. |
| **4. Drop `namespace: learn` from the YAMLs** | Falls back to `default`. Simplest, but you lose the partition. |

**Recommendation:** stick with option 1. The "create the namespace first" rule is good muscle memory and matches how real teams ship K8s — namespace manifest is committed alongside the workloads it contains.

### Gotcha: `kubectl get pods` only shows the current namespace

If you can't find a Pod you just created, you probably created it in a different namespace. `kubectl get pods` defaults to whatever namespace your context points at — usually `default`. Use `-A` (or `--all-namespaces`) to see everything:

```bash
kubectl get pods -A
```

### Gotcha: namespace in YAML overrides `-n` on the command line

If a manifest has `metadata.namespace: foo`, `kubectl apply -f` ignores any `-n bar` you pass. Either set the namespace in the YAML or leave it out — don't mix both, or your "I'll apply this to dev" command will silently land in prod.

---

*Notes will be added here as each component is covered.*
