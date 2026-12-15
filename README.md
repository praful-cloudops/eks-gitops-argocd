# eks-gitops-argocd

An Amazon EKS cluster built with Terraform, with the AWS Load Balancer Controller and ArgoCD installed through Helm. Workloads are deployed GitOps-style: ArgoCD watches `gitops/apps` (app-of-apps), so merging to `main` is the deployment. Services are exposed through Kubernetes Ingress backed by an ALB with ACM TLS.

> Reference implementation. Account IDs, domains and certificate ARNs are placeholders.

## How it fits together
```
terraform/
  vpc.tf      3 AZs, private subnets for nodes, subnet tags for ALB discovery
  eks.tf      EKS 1.31, managed node group, core add-ons + EBS CSI driver
  irsa.tf     IAM roles for service accounts (LB controller, EBS CSI)
  addons.tf   Helm: aws-load-balancer-controller, argo-cd

gitops/
  apps/root.yaml          app-of-apps, syncs every Application in apps/
  apps/sample-api.yaml    Helm chart below (sync wave 1)
  apps/storage-demo.yaml  StatefulSet on gp3 EBS volumes (sync wave 0)
  charts/sample-api/      Deployment, Service, Ingress (ALB), HPA, PDB
  manifests/storage-demo/ StorageClass + Redis StatefulSet with PVC template
```

## Run it
```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
terraform init && terraform apply

aws eks update-kubeconfig --name demo-eks --region us-east-1
kubectl apply -f ../gitops/apps/root.yaml
kubectl get applications -n argocd
kubectl get ingress -A
```

## Design notes
- **IRSA over node roles.** Only the controller pods get the IAM permissions they need; the node role stays minimal, so a compromised workload can't create load balancers or volumes.
- **Sync waves.** Storage (wave 0) syncs before the API (wave 1). ArgoCD retries with backoff, and `selfHeal` reverts manual drift in the cluster.
- **Safe rollouts.** `maxUnavailable: 0`, readiness probes on `/readyz` and a PodDisruptionBudget keep capacity up during deploys and node drains. The ALB health check uses `/healthz`.
- **Cost.** One NAT gateway and a small node group keep a demo cluster cheap. `terraform destroy` removes everything. Delete the Ingress first so the controller cleans up its ALB.

See [docs/runbook.md](docs/runbook.md) for deploy, validation and rollback steps.
