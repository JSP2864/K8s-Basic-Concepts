# Networking — Learning Notes

How traffic gets **in to** and **between** workloads in the cluster.

| File | Component | Status |
|---|---|---|
| `service.yml` | Service (NodePort) | ⏳ in progress |
| _(same file)_ | Service — ClusterIP | ✅ understood |
| _(same file)_ | Service — LoadBalancer | ⬜ |
| _(coming)_ | Ingress | ⬜ |
| _(coming)_ | NetworkPolicy | ⬜ |

---

## Service

One **stable address** for a set of Pods, with built-in load balancing.

> **Why you need it:** Pod IPs change every time a Pod is recreated. A Service gives you a fixed IP + DNS name that always points to the *current* set of Pods matching its label selector.

**How it finds Pods**

Same `selector` pattern as ReplicaSet — but no `template`. A Service doesn't *create* Pods, it just **routes traffic** to whichever existing Pods match.

```yaml
spec:
  selector:
    app: learn-app          # any Pod with this label becomes a backend
```

The list of actual Pod IPs behind a Service is called its **Endpoints** object — auto-maintained by Kubernetes.

```bash
kubectl get endpoints learn-app-svc      # see the real Pod IPs
```

**`port` vs `targetPort` — they are different**

```yaml
ports:
  - port: 80          # ← what the Service exposes (clients connect here)
    targetPort: 3000  # ← what the Pod's container actually listens on
```

Clients hit `learn-app-svc:80`; the Service forwards to `<pod-ip>:3000`. They don't have to match — and usually don't.

### Service types

| Type | What it does | When to use |
|---|---|---|
| **ClusterIP** *(default)* | Internal cluster-only virtual IP + DNS name | Pod-to-Pod communication inside the cluster |
| **NodePort** | Opens a static port (30000-32767) on every node's IP | Quick external access for dev / minikube |
| **LoadBalancer** | Provisions a real cloud load balancer (AWS ELB, GCP LB, etc.) | Production external traffic on cloud K8s |
| **ExternalName** | DNS CNAME alias to an external host | Niche — wrapping an external DB behind a cluster DNS name |

On minikube, `LoadBalancer` behaves like `NodePort` unless you run `minikube tunnel`.

### Using NodePort to reach the app from the browser

We switched `service.yml` to `type: NodePort` so the app is reachable from outside the cluster — specifically, from your browser.

```yaml
spec:
  type: NodePort
  ports:
    - port: 80          # ClusterIP port (in-cluster)
      targetPort: 3000  # port on the Pod
      nodePort: 30080   # port on the NODE (browser hits this)
```

**Three ports in one block — keep them straight:**

| Field | Who sees it | What it is |
|---|---|---|
| `nodePort: 30080` | The outside world | Port opened on every node's IP. Browser → `<node-ip>:30080` |
| `port: 80` | Other Pods in the cluster | The Service's own ClusterIP port |
| `targetPort: 3000` | The Pod | Where the container actually listens |

A NodePort Service is a **superset** of ClusterIP — you still get the internal cluster IP/DNS, *plus* the node-level external port.

**Commands to try**

```bash
# Apply in this order — namespace must exist before its tenants:
kubectl apply -f k8s/config/namespace.yml
kubectl apply -f k8s/workloads/deployment.yml
kubectl apply -f k8s/networking/service.yml

kubectl get svc -n learn                         # see NodePort 30080 listed
kubectl get endpoints learn-app-svc -n learn     # actual Pod IPs behind it

# Open in browser (minikube):
minikube service learn-app-svc -n learn          # opens browser automatically
minikube service learn-app-svc -n learn --url    # just prints the URL

# Or get the node IP yourself:
minikube ip                                      # e.g. 192.168.49.2
# → open http://192.168.49.2:30080 in your browser

# Test internal ClusterIP still works (from a Pod IN the same ns):
kubectl run tmp --rm -it --image=busybox -n learn -- sh
wget -qO- http://learn-app-svc:80                # short DNS works in-ns

# From a different ns, you need the full DNS name:
# wget -qO- http://learn-app-svc.learn.svc.cluster.local:80

kubectl delete -f k8s/networking/service.yml
```

### Service and Deployment must share a namespace

A Service can only select Pods in **its own namespace**. Our `service.yml` pins `namespace: learn` — the same as the Deployment — so its selector finds the Pods. If they lived in different namespaces, the Service would have zero endpoints even with a perfect label match.

### Gotcha: Service selector and Deployment selector are independent

A Service doesn't know about your Deployment — it only knows the label selector you gave it. If you change your Pod labels in the Deployment but forget to update the Service's selector, traffic silently goes to zero backends. Always cross-check:

```bash
kubectl get endpoints learn-app-svc          # should show 3 IPs, not <none>
```

`<none>` = your selector matches no Pods.

---

*Notes will be added here as each component is covered.*
