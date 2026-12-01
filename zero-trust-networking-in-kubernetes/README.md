<picture><source media="(prefers-color-scheme: dark)" srcset="https://nextwork.ai/static/nextwork-logo-paper.svg" /><img src="https://nextwork.ai/static/nextwork-logo-leather.svg" alt="NextWork" width="300" /></picture>

# Zero Trust Networking in Kubernetes

**Project Link:** [View Project](https://nextwork.ai/projects/cc3322ab-6a90-4992-9e35-2f313d2e27bb)

**Author:** Dennis Chigozirim

---

![](https://nextwork.ai/vibrant_orange_loyal_hoiho/uploads/cc3322ab-6a90-4992-9e35-2f313d2e27bb_cunig16p)

## Project Overview: Zero Trust Networking with Terraform

### What this project builds

In this project, I'm building a local 3-tier microservice application (frontend, API, database) using Terraform and Kubernetes so that I can implement a zero-trust network security posture with default-deny NetworkPolicies and RBAC.

## Architecture

![Animated architecture of the zero-trust setup: Terraform deploys frontend, API and database namespaces into a local Kind cluster; default-deny NetworkPolicies block everything except the allowed frontend to API and API to database paths, and frontend to database is blocked](architecture.gif)

What the setup does:

- **Terraform** deploys three namespaces (frontend, API, database) into a local **Kind** cluster named `zero-trust`.
- A **default-deny NetworkPolicy** in each namespace blocks all pod-to-pod traffic.
- **Allow-list policies** then open only the paths that are needed: DNS, frontend to API, and API to database.
- Any other path, such as frontend straight to the database, stays blocked.
- **RBAC** adds a second layer: a ServiceAccount has no permissions in other namespaces until a Role is bound to it.

The editable source is [`architecture.drawio`](architecture.drawio). Open it in [draw.io](https://app.diagrams.net) to change it.

## Setting Up a Local Kubernetes Cluster with Kind

### Installing Kind and preparing the environment

In this step, I'm installing Kind so that I can create a local single-node Kubernetes cluster and confirm network policy support is active.

![Setting Up a Local Kubernetes Cluster with Kind](https://nextwork.ai/vibrant_orange_loyal_hoiho/uploads/cc3322ab-6a90-4992-9e35-2f313d2e27bb_r77f89af)

### Cluster name and kubectl context

My cluster is named `zero-trust` and the kubectl context is `kind-zero-trust`.

## Deploying a 3-Tier Application with Terraform

### Configuring namespaces, deployments, and services

In this step, I'm setting up the Terraform Kubernetes provider to connect to my Kind cluster and deploy a 3-tier application across three namespaces so that I can verify the pods can communicate freely before securing them.

![Deploying a 3-Tier Application with Terraform](https://nextwork.ai/vibrant_orange_loyal_hoiho/uploads/cc3322ab-6a90-4992-9e35-2f313d2e27bb_vblbpkvk)

### Discovering the open networking problem

When I ran the connectivity test, I observed that the frontend pod successfully connected to the database service and received the default Nginx HTML page. This is a concern because there are currently no network restrictions; any pod can freely communicate with any other pod across namespaces. This violates the principle of least privilege and means a compromised frontend would have direct, unrestricted access to sensitive backend data.

## Proving the Security Gap: Unrestricted Pod Communication

### Testing default Kubernetes networking behavior

In this step, I'm testing cross-namespace network connectivity (including an unauthorized connection from the database back to the frontend) to demonstrate that Kubernetes allows all traffic by default, leaving the application exposed without network restrictions.

![Proving the Security Gap: Unrestricted Pod Communication](https://nextwork.ai/vibrant_orange_loyal_hoiho/uploads/cc3322ab-6a90-4992-9e35-2f313d2e27bb_wj5v7ri1)

### Why default networking is a production security risk

The default posture is a risk because any pod can communicate with any other pod across all namespaces without restriction. This violates the principle of least privilege; if an attacker compromises a single container (like the frontend), they have unrestricted lateral access to sensitive backend services and databases.

## Enforcing Zero Trust: Applying Default-Deny Policies

### Blocking all traffic with Terraform-managed policies

In this step, I'm setting up default-deny NetworkPolicy resources for all three namespaces so that I can block all pod-to-pod traffic by default and establish the foundation for a Zero Trust security model.

![Enforcing Zero Trust: Applying Default-Deny Policies](https://nextwork.ai/vibrant_orange_loyal_hoiho/uploads/cc3322ab-6a90-4992-9e35-2f313d2e27bb_qeilhoha)

### How empty pod selectors enforce isolation

An empty `pod_selector` means it applies to all pods in the namespace, and because there are no rules defined in the ingress or egress sections, the policy defaults to denying all traffic to and from those pods.

## Building Explicit Trust: Allowing Only Authorized Traffic

### Writing allow-list policies for frontend→API→database

In this step, I'm setting up explicit allow-list NetworkPolicies for DNS and the specific frontend-to-API and API-to-database traffic paths so that I can restore necessary connectivity while keeping all unauthorized cross-namespace communication blocked.

### Why both egress and ingress policies are required

Both policies are needed because Kubernetes NetworkPolicies are stateful and evaluated at both ends of the connection. The sender's pod must be allowed to initiate the egress traffic, and the receiver's pod must explicitly allow the incoming ingress traffic. If either side lacks an allow rule, the default-deny policy on that side will drop the packets.

## Secret Mission: RBAC Restrictions with Terraform

![Secret Mission: RBAC Restrictions with Terraform](https://nextwork.ai/vibrant_orange_loyal_hoiho/uploads/cc3322ab-6a90-4992-9e35-2f313d2e27bb_2qkgzszq)

### How RBAC default-deny differs from network policies

In this project extension, I learned that RBAC works by defaulting to deny all actions. Kubernetes roles are additive and permission-granting only; if you don't explicitly bind a Role or ClusterRole to a ServiceAccount, it has no permissions to access resources in other namespaces.

## Reflections and Key Takeaways

### Tools and concepts mastered

The key tools I used include Terraform for Infrastructure as Code (IaC), Kind for creating a local Kubernetes cluster, and kubectl for cluster management and debugging. Key concepts I learnt include implementing a zero-trust security model using default-deny NetworkPolicies, explicitly allow-listing traffic between specific tiers (frontend, API, database), and understanding how RBAC restricts access based on ServiceAccounts.

### Time and challenges

This project took me approximately 1 to 2 hours. The most challenging part was troubleshooting Terraform's state file after an interrupted apply, which caused it to lose track of the existing namespaces and deployments, requiring me to manually import those resources back into the state before the NetworkPolicies could be applied correctly.

### Learning goals and next steps

I did this project today to learn how to secure Kubernetes workloads using default-deny NetworkPolicies and enforce cross-namespace traffic rules via Terraform. Another skill I want to learn is implementing mutual TLS (mTLS) with a service mesh like Istio or Linkerd for even deeper zero-trust security at the application layer.
