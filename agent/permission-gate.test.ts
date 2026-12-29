// Run: node agent/permission-gate.test.ts
import assert from "node:assert/strict";
import { isRisky } from "./extensions/permission-gate.ts";

const asks = String.raw`
git commit -m x
cd a && git push
git -C repo commit -m test
git -C "my repo" push
git -c user.name=x --no-pager push
git -c a="b c" push
~/kubectl delete pod a
kubectl get secret a -o yaml
kubectl -n prod get pods,secrets
kubectl config view --raw
helm get values a
terraform output -json
terraform state show a.b
talosctl get machineconfig -o yaml
clusterctl get kubeconfig a
ssh root@h uptime
/usr/bin/ssh h
bash -c 'ssh h'
x=$(ssh h id)
sudo ls
kubectl apply -f x.yml
kubectl -n prod delete pod a
kubectl --context=prod -n "my ns" scale deploy/a --replicas 0
kubectl get pods && kubectl delete pod a
kubectl get pods -o name | xargs kubectl delete
kubectl exec -it a -- sh
kubectl rollout restart deploy/a
/usr/local/bin/kubectl drain n1
KUBECONFIG=x kubectl apply -f y
bash -c "kubectl delete ns a"
helm upgrade a ./a
helm -n x uninstall a
terraform apply
terraform -chdir=infra destroy
terraform state rm a.b
tofu apply
ansible-playbook site.yml
ansible all -m reboot
docker compose down
docker compose -f a.yml down -v
docker rm -f a
docker system prune
talosctl -n 10.0.0.1 reset
clusterctl delete --all
`;
const runs = String.raw`
git status
git log --oneline
git add .
git stash
ls ~/.ssh
kubectl get pods -A
kubectl -n secret-store get pods
kubectl get externalsecrets
kubectl -n prod logs -f a
kubectl --context prod describe node n1
kubectl rollout status deploy/a
kubectl config current-context
kubectl --help
which kubectl
helm list -A
helm template ./a
terraform plan
terraform -chdir=infra validate
terraform state list
ansible-playbook site.yml --check
ansible-playbook --syntax-check site.yml
ansible-lint
docker ps
docker build -t a .
docker run --rm a
docker compose up -d
docker compose logs a
talosctl -n 10.0.0.1 health
clusterctl describe cluster a
go test ./...
python3 test_report.py
`;
const lines = (text: string) => text.trim().split("\n");
for (const c of lines(asks)) assert(isRisky(c), `should ask: ${c}`);
for (const c of lines(runs)) assert(!isRisky(c), `should run: ${c}`);
assert(isRisky("kubectl \\\n  delete pod a"), "should ask: line continuation");
assert(isRisky("ls\nkubectl delete pod a"), "should ask: second line");
const start = performance.now();
isRisky("cat <<E\n" + "a=/x/".repeat(40_000)); // took 50 s when the path pattern was quadratic
assert(performance.now() - start < 1000, "long command is slow");
console.log("permission gate: ok");
