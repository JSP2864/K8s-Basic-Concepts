# Workloads — Learning Notes

Components that **run your application** on Kubernetes.

| File | Component | Status |
|---|---|---|
| `pod.yml` | Pod | ✅ covered |
| `replicaset.yml` | ReplicaSet | ✅ covered |
| `deployment.yml` | Deployment | ⏳ in progress |
| _(coming)_ | StatefulSet | ⬜ |
| _(coming)_ | DaemonSet | ⬜ |
| _(coming)_ | Job / CronJob | ⬜ |

---

## Pod

The smallest deployable unit in Kubernetes. One or more containers that
share the same network namespace (same IP, same localhost) and can share
storage volumes.

**Key facts**

- A Pod is **mortal** — if it dies, it stays dead. Nothing recreates it.
- All containers in a Pod run on the **same node**.
- You almost never create bare Pods in production. You wrap them in a
  controller (ReplicaSet, Deployment, etc.) that manages their lifecycle.

**Commands tried**

```bash
kubectl apply -f pod.yml
kubectl get pods
kubectl describe pod learn-app-pod
kubectl logs learn-app-pod
kubectl delete -f pod.yml
```

---

## ReplicaSet

A controller that **keeps N copies** of a Pod running at all times.

> **A ReplicaSet only cares about the *number* of matching Pods — nothing else.** Not their image, not their config, not their health beyond "is it running". If the count is right, it's happy.

**Key facts**

- Uses a `selector` (label match) to find which Pods it owns.
- Uses a `template` (Pod blueprint) to create new Pods when count drops.
- If a Pod dies → ReplicaSet notices → creates a replacement.
- Scaling = change `replicas:` and re-apply.
- **You usually don't write these directly** — Deployments create them
  for you and add rolling updates on top.

**Commands to try**

```bash
kubectl apply -f replicaset.yml
kubectl get rs
kubectl get pods -l app=learn-app          # see the 3 pods
kubectl delete pod -l app=learn-app        # delete one
kubectl get pods -l app=learn-app          # a new one appears
kubectl scale rs/learn-app-rs --replicas=5
kubectl delete -f replicaset.yml
```

### Gotcha: `name` vs `labels` — they are not the same thing

```yaml
metadata:
  name: learn-app-rs      # ← identity. Unique per namespace.
  labels:                 # ← tags. Arbitrary key:value pairs.
    app: learn-app
```

- **`name`** is the object's identity. `kubectl get rs learn-app-rs` finds it by name.
- **`labels`** are just sticky notes on the object. Query by them with `-l`: `kubectl get rs -l app=learn-app`.

**Three different label blocks in a ReplicaSet — don't confuse them**

```yaml
metadata:
  labels:
    app: learn-app          # (1) labels ON the ReplicaSet itself
spec:
  selector:
    matchLabels:
      app: learn-app        # (2) which Pods does this RS own?
  template:
    metadata:
      labels:
        app: learn-app      # (3) labels stamped onto each new Pod
```

- **(1)** is cosmetic — helps *you* find the ReplicaSet later. The RS works without it.
- **(2)** and **(3)** are the important pair. They **must match**, otherwise the ReplicaSet creates Pods it doesn't recognize as its own and spawns more forever.

Mental model: `name` = "what's this object called", `labels` = "sticky notes on it so other things can find it later".

### Does a ReplicaSet identify an unlabeled Pod?

**No.** A ReplicaSet finds Pods *purely by label selector*. An unlabeled Pod is invisible to it.

Every few seconds the RS does:

1. List all Pods in the namespace matching its `selector`.
2. Count them.
3. If count < `replicas` → create more from `template`. If count > `replicas` → delete some.

A Pod with no matching label never shows up in step 1.

**What happens in practice**

| Scenario | Result |
|---|---|
| `pod.yml` has **no** `app: learn-app` label + RS running | Two unrelated things. RS creates its own 3 pods. The bare pod just sits there, owned by nothing. |
| `pod.yml` has matching label, applied **before** the RS | RS sees 1 pod, **adopts it** (sets its `ownerReference`), creates 2 more to reach `replicas: 3`. |
| `pod.yml` has matching label, applied **after** RS has 3 | RS sees 4 matching pods, **deletes one** to get back to 3. |

**Conclusion:** labels are how controllers find and own their Pods. Even on a standalone Pod, add `app: <name>` so the habit is built in. (Our `pod.yml` now does.)

---

## Deployment

A controller that **manages a ReplicaSet** and adds **rolling updates** and **rollbacks** on top.

> **The stack:** `Deployment → ReplicaSet → Pods`. You write the Deployment. It creates the ReplicaSet. The ReplicaSet creates the Pods.

**Why not just use ReplicaSet?**

A ReplicaSet is dumb about *changes*. If you edit the image in a RS spec, **existing Pods keep running the old image** — only Pods created after the change get the new one. There's no graceful, automated rollout.

A Deployment fixes this:

1. You change the Pod template (e.g. new image).
2. Deployment creates a **new** ReplicaSet with the new template.
3. Gradually scales new RS up while scaling old RS down (rolling update).
4. Keeps old RS around (at 0 replicas) so you can **roll back** instantly.

**Key facts**

- Almost always the object you actually write. `Pod` and `ReplicaSet` are mostly for learning what's underneath.
- `strategy.type: RollingUpdate` (default) vs `Recreate`. Recreate = downtime; only for apps that can't run two versions side-by-side.
- `maxUnavailable` / `maxSurge` tune how aggressive the rollout is.
- Each rollout creates a revision. You can list and revert them.

**Commands to try**

```bash
kubectl apply -f deployment.yml
kubectl get deploy,rs,pods -l app=learn-app    # see all 3 layers at once

# Trigger a rolling update (new image tag):
kubectl set image deploy/learn-app-deploy myapp-container=learn-app:1.1.0
kubectl rollout status deploy/learn-app-deploy
kubectl get rs -l app=learn-app                # old RS at 0, new RS at 3

# Force a re-roll WITHOUT changing the image tag
# (useful when you rebuilt the same tag and need Pods to re-pull):
kubectl rollout restart deploy/learn-app-deploy
kubectl rollout status deploy/learn-app-deploy

# Roll back:
kubectl rollout undo deploy/learn-app-deploy
kubectl rollout history deploy/learn-app-deploy

kubectl delete -f deployment.yml
```

> **`rollout restart` vs `set image`** — `set image` swaps to a new tag. `rollout restart` keeps the same tag but stamps a new annotation on the Pod template, which triggers a fresh rolling update. Use it whenever you rebuilt `learn-app:1.0.0` locally and need the cluster to pull the new bits.

### So do I still need `pod.yml` and `replicaset.yml`?

For a real cluster: **no**. Deployment is a superset.

```
Pod  ⊂  ReplicaSet  ⊂  Deployment
```

- A **ReplicaSet** is a Pod + "keep N copies alive."
- A **Deployment** is a ReplicaSet + "and let me update them safely."

You only ever apply *one* of them for the same app — applying all three would create three unrelated things fighting for the same labels.

We're keeping `pod.yml` and `replicaset.yml` in this folder as **reference** — so we can see the layers a Deployment is built on. In production, you write the Deployment and let it create the ReplicaSet and Pods for you.

### Pinning to a namespace via `metadata.namespace`

Our `deployment.yml` declares `namespace: learn` so it always lands in the same place — no `-n` flag needed on every command. The namespace itself comes from `../config/namespace.yml` and must be applied first.

```bash
kubectl apply -f ../config/namespace.yml         # 1. create the room
kubectl apply -f deployment.yml                  # 2. furniture goes in it
```

If you'd rather use `default`, delete the `namespace: learn` line.

> **Reminder:** if `metadata.namespace` is set in the YAML, `kubectl apply -f -n other` is *ignored*. The YAML wins.

### Gotcha: don't manage the ReplicaSet a Deployment owns

The Deployment creates and manages its ReplicaSet for you. If you `kubectl edit` or `kubectl scale` the ReplicaSet directly, the Deployment will overwrite your change on the next reconcile. **Always operate on the Deployment, not its ReplicaSet.**

---

*Add notes here as we cover each new workload component.*
