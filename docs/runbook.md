# Runbook

## Deploy a change
1. Change the chart or values under `gitops/` in a pull request.
2. CI runs `helm lint`, renders the chart and validates every manifest with kubeconform.
3. Merge to `main`. ArgoCD picks it up within about 3 minutes, or sync now:
   ```bash
   argocd app sync sample-api
   ```

## Validate a rollout
```bash
kubectl -n argocd get applications               # Synced / Healthy
kubectl -n sample-api rollout status deploy/sample-api
kubectl -n sample-api get pods,hpa,pdb
kubectl -n sample-api get ingress sample-api     # ALB address
curl -s https://api.example.com/healthz
```
If pods are not Ready, check `kubectl -n sample-api describe pod <name>` and the readiness probe events first.

## Roll back
Git is the source of truth, so roll back with a revert:
```bash
git revert <bad-commit> && git push
```
For an urgent rollback, `argocd app rollback sample-api <history-id>` works, but turn off auto-sync first or ArgoCD will move it forward again, and follow up with a revert in Git.

## Ingress has no address
- `kubectl -n kube-system logs deploy/aws-load-balancer-controller`
- Check the public subnets carry `kubernetes.io/role/elb = 1`.
- Check the service account annotation points to the IRSA role from `terraform output lb_controller_role_arn`.

## PVC stuck in Pending
- `gp3` uses `WaitForFirstConsumer`, so the PVC binds only once the pod is scheduled.
- Check the EBS CSI controller pods in `kube-system` and their IRSA role.

## Tear down
```bash
kubectl delete -f gitops/apps/root.yaml   # removes apps, Ingress and ALB
cd terraform && terraform destroy
```
