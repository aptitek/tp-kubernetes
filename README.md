# Lab 2 — Orchestration Kubernetes (`kind` / `k3d`), Auto-Guérison & Canary

> **Dépôt compagnon du cursus Aptispace (Jour 5 : Migration Compose → Kubernetes, Probes, Self-Healing Chaos Monkey & Déploiement Canary 80/20).**
> Outillage reproductible verrouillé dans **`mise.toml`** et gouverné par **`garde-fou`**.

## Membres du groupe (obligatoire)

- **NOM Prénom 1** (`@pseudo-github-1`)
- **NOM Prénom 2** (`@pseudo-github-2`)

## Démarrage rapide (`kind` + `kubectl` + `kubeconform` via `mise`)

Aucun client Kubernetes global n'est requis sur la machine hôte : seuls `docker` et `mise` suffisent.

```bash
# 1. Installer task, jq, kind, kubectl, kubeconform, lefthook et garde-fou
mise install

# 2. Valider la gouvernance Garde-Fou et les schémas Kubernetes
mise run check

# 3. Créer le cluster local Kubernetes-in-Docker (1 control-plane + 2 workers)
mise run cluster:up

# 4. Déployer le namespace, ConfigMaps, PostgreSQL (PVC), webapp v1 (4) & v2 Canary (1)
mise run deploy

# 5. Créer le Secret PostgreSQL hors dépôt Git (ne jamais commiter de vrai secret)
kubectl create secret generic db-credentials \
  -n aptispace-prod \
  --from-literal=username=app_user \
  --from-literal=password=replace-me-locally

# 6. Éprouver la répartition Canary 80/20 et l'auto-guérison Chaos Monkey
mise run verify
```

> **Alternative `k3d` :** vous pouvez également créer le cluster avec `k3d cluster create aptispace-lab -p "127.0.0.1:8080:30080@agent:0"` et réutiliser exactement les mêmes manifestes `k8s/` et commandes `kubectl` !

## Commandes `mise run` / `task`

| Commande | Action |
| :--- | :--- |
| `mise run check` | `garde check --no-cache` + validation stricte `kubeconform` |
| `mise run cluster:up` | Crée le cluster local `kind` (`aptispace-lab`) |
| `mise run deploy` | Applique les manifestes déclaratifs `k8s/` dans `aptispace-prod` |
| `mise run verify` | Vérifie les 5 Endpoints, le split Canary et relance un Pod tué |
| `mise run cluster:down` | Détruit proprement le cluster local `kind` |

## Transparence IA & Post-Mortem

Consignez ici l'usage éventuel d'un assistant IA, les observations `kubectl describe` / `kubectl logs` effectuées et le bilan de vos tests de bascule Canary et de rollback (`kubectl scale deployment/webapp-v2 --replicas=0`).
