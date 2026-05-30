# K8s Learning — Mind Map

A live visual of what we've covered, what's next, and how the pieces fit.
Updated as new components are learned.

> Diagrams use **Mermaid** — render natively in GitHub, VS Code (with the Markdown Preview Mermaid extension), and most markdown viewers.

---

## 1. Mind map: components by category

```mermaid
mindmap
  root((Kubernetes))
    Workloads
      Pod ✅
        single instance
        mortal
        rarely written directly
      ReplicaSet ✅
        keeps N pods alive
        only cares about count
      Deployment ✅
        manages ReplicaSet
        rolling updates
        rollbacks
      StatefulSet ⬜
      DaemonSet ⬜
      Job / CronJob ⬜
    Networking
      Service ✅
        ClusterIP
        NodePort current
        LoadBalancer
        ExternalName
      Ingress ⬜
      NetworkPolicy ⬜
    Config
      Namespace ✅
        virtual cluster
        name + RBAC + quota scope
        not a network boundary
      ConfigMap ⬜
      Secret ⬜
      ServiceAccount ⬜
    Storage
      Volume ⬜
      PersistentVolume ⬜
      PVC ⬜
      StorageClass ⬜
```

---

## 2. How the pieces fit together (relationship diagram)

What you've actually built so far, from the browser all the way down to a running container:

```mermaid
flowchart TD
    Browser[🌐 Browser]
    Node["Node IP : 30080<br/>(NodePort)"]
    SVC["Service: learn-app-svc<br/>type: NodePort<br/>port: 80 → targetPort: 3000"]
    EP["Endpoints<br/>(auto-maintained list of Pod IPs)"]
    DEP["Deployment: learn-app-deploy<br/>replicas: 3"]
    RS["ReplicaSet<br/>(auto-created by Deployment)"]
    P1["Pod 1<br/>app: learn-app"]
    P2["Pod 2<br/>app: learn-app"]
    P3["Pod 3<br/>app: learn-app"]
    C1[container :3000]
    C2[container :3000]
    C3[container :3000]

    Browser -->|http://node-ip:30080| Node
    Node --> SVC
    SVC -.selector: app=learn-app.-> EP
    EP --> P1
    EP --> P2
    EP --> P3
    DEP -->|owns| RS
    RS -->|owns + creates| P1
    RS -->|owns + creates| P2
    RS -->|owns + creates| P3
    P1 --> C1
    P2 --> C2
    P3 --> C3

    classDef done fill:#d4f5d4,stroke:#2a7a2a,color:#000
    classDef pod fill:#e8f0ff,stroke:#3060c0,color:#000
    classDef external fill:#fff3d4,stroke:#a07020,color:#000
    class DEP,RS,SVC,EP done
    class P1,P2,P3,C1,C2,C3 pod
    class Browser,Node external
```

**Read it top to bottom:** browser hits the node's port → node forwards to the Service → Service uses its selector to find Pods via Endpoints → each Pod's container is listening on 3000.

**Read it bottom to top:** Deployment creates the ReplicaSet, ReplicaSet creates the Pods, Pods carry the `app: learn-app` label that the Service's selector matches.

---

## 3. The progression we followed

```mermaid
flowchart LR
    A[Pod<br/>run it] --> B[ReplicaSet<br/>keep N alive]
    B --> C[Deployment<br/>update safely]
    C --> D[Service<br/>stable address]
    D --> N[Namespace<br/>partition the cluster]
    N --> E[ConfigMap/Secret<br/>inject config<br/>⬜ next?]
    E --> F[Ingress<br/>HTTP routing<br/>⬜]
    F --> G[PV/PVC<br/>persistent disk<br/>⬜]

    classDef done fill:#d4f5d4,stroke:#2a7a2a,color:#000
    classDef next fill:#fff3d4,stroke:#a07020,color:#000
    classDef todo fill:#f0f0f0,stroke:#888,color:#000
    class A,B,C,D,N done
    class E next
    class F,G todo
```

Each step solves a real problem the previous step left open:

| Step | Problem it solves |
|---|---|
| **Pod** | Run a container on the cluster |
| **ReplicaSet** | "Pods die and stay dead" — keep N alive |
| **Deployment** | "Updates are unsafe" — roll out gradually, roll back |
| **Service** | "Pod IPs change" — give us one stable address |
| **Namespace** | "Everything is in one bucket" — partition for envs/teams/quota |
| **ConfigMap/Secret** | "Config is baked into images" — inject at runtime |
| **Ingress** | "NodePort exposes random ports" — proper HTTP routing |
| **PV/PVC** | "Pods lose data on restart" — persistent disk |

---

*Legend: ✅ covered · ⏳ in progress · ⬜ not yet*
