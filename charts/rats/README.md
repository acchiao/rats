# rats

![Version: 0.1.0](https://img.shields.io/badge/Version-0.1.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 0.0.0](https://img.shields.io/badge/AppVersion-0.0.0-informational?style=flat-square)

Django web, Celery worker and Celery beat for rats

## Source Code

* <https://github.com/acchiao/rats>

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| beat.affinity | object | `{}` | Affinity rules for the beat pods |
| beat.enabled | bool | `true` | Deploy Celery beat. Fixed at one replica, a second beat dispatches every scheduled task twice. |
| beat.nodeSelector | object | `{}` | Node labels the beat pods require |
| beat.resources | object | `{"limits":{"memory":"256Mi"},"requests":{"cpu":"10m","memory":"128Mi"}}` | Beat pod resources |
| beat.tolerations | list | `[]` | Tolerations for the beat pods |
| env | object | `{"DJANGO_ADMIN_URL":"admin/","DJANGO_ALLOWED_HOSTS":"rats.dev","DJANGO_GCP_STORAGE_BUCKET_NAME":"","MAILGUN_DOMAIN":"","POSTGRES_HOST":"","POSTGRES_PORT":"5432"}` | Plain environment variables shared by every container (name: value). Values must be strings: quote numbers and booleans, and use --set-string on the CLI. POSTGRES_HOST, POSTGRES_PORT, DJANGO_GCP_STORAGE_BUCKET_NAME and MAILGUN_DOMAIN are required. Other empty values are skipped so they cannot shadow the same key in existingSecret. Set WEB_CONCURRENCY and CELERY_WORKER_CONCURRENCY here, both default to 2 in the image. |
| existingSecret | string | `""` | Required. Name of an existing Secret loaded with envFrom into every container. Create it with External Secrets. Must hold DJANGO_SECRET_KEY, POSTGRES_USER, POSTGRES_PASSWORD, POSTGRES_DB, MAILGUN_API_KEY, SENTRY_DSN and REDIS_URL. |
| fullnameOverride | string | `""` | Replaces the whole generated name prefix (<release>-rats) on every resource |
| image.pullPolicy | string | `"IfNotPresent"` | IfNotPresent is safe because tags are immutable git SHAs |
| image.repository | string | `"ghcr.io/acchiao/rats"` | Image built by .github/workflows/ci.yml |
| image.tag | string | `""` | Required. Full git SHA tag from the CI publish job. Do not deploy latest. |
| imagePullSecrets | list | `[]` | Names of existing registry Secrets, as a list of {name: ...}. Not needed while the image is public. |
| ingress.annotations | object | `{}` | Ingress annotations, e.g. for cert-manager or the ingress controller |
| ingress.className | string | `""` | IngressClass name. Empty uses the cluster default. |
| ingress.enabled | bool | `false` | Create an Ingress for the web Service |
| ingress.hosts | list | `[{"host":"rats.dev","paths":[{"path":"/","pathType":"Prefix"}]}]` | Hosts and paths routed to the web Service. Each host must also be in env.DJANGO_ALLOWED_HOSTS. |
| ingress.tls | list | `[]` | TLS entries as a list of {secretName, hosts} |
| migrate.activeDeadlineSeconds | int | `240` | Keep below helm's --timeout (default 5m), or the install or upgrade fails while the Job still runs |
| migrate.enabled | bool | `true` | Run manage.py migrate as a pre-install and pre-upgrade hook. It runs under the namespace's default ServiceAccount unless serviceAccount.create is false. |
| migrate.resources | object | `{"limits":{"memory":"512Mi"},"requests":{"cpu":"100m","memory":"256Mi"}}` | Migrate Job resources |
| nameOverride | string | `""` | Replaces the chart name (rats) in resource names and labels |
| podAnnotations | object | `{}` | Annotations added to the web, worker and beat pods |
| podSecurityContext | object | `{"fsGroup":1000,"runAsGroup":1000,"runAsNonRoot":true,"runAsUser":1000,"seccompProfile":{"type":"RuntimeDefault"}}` | Pod security context for every pod. The ids match USER 1000 in the image. |
| securityContext | object | `{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]}}` | Container security context for every container |
| service | object | `{"port":80,"type":"ClusterIP"}` | Service in front of the web pods. It forwards port to gunicorn on 5000. |
| serviceAccount.annotations | object | `{}` | e.g. iam.gke.io/gcp-service-account for Workload Identity (GCS bucket) |
| serviceAccount.create | bool | `true` | Create a ServiceAccount for the web, worker and beat pods |
| serviceAccount.name | string | `""` | Defaults to the chart fullname, or to "default" when create is false |
| web.affinity | object | `{}` | Affinity rules for the web pods |
| web.nodeSelector | object | `{}` | Node labels the web pods require |
| web.pdb.enabled | bool | `true` | Create a PodDisruptionBudget for the web pods |
| web.pdb.maxUnavailable | int | `1` | maxUnavailable, not minAvailable: it cannot block a node drain forever at replicas: 1 |
| web.replicas | int | `2` | Web pods, each running gunicorn with WEB_CONCURRENCY uvicorn workers |
| web.resources | object | `{"limits":{"memory":"512Mi"},"requests":{"cpu":"100m","memory":"256Mi"}}` | Web pod resources |
| web.tolerations | list | `[]` | Tolerations for the web pods |
| worker.affinity | object | `{}` | Affinity rules for the worker pods |
| worker.enabled | bool | `true` | Deploy the Celery worker |
| worker.nodeSelector | object | `{}` | Node labels the worker pods require |
| worker.replicas | int | `1` | Celery worker pods |
| worker.resources | object | `{"limits":{"memory":"768Mi"},"requests":{"cpu":"100m","memory":"256Mi"}}` | Worker pod resources. The memory limit is sized for CELERY_WORKER_CONCURRENCY=2, raise it with concurrency. |
| worker.tolerations | list | `[]` | Tolerations for the worker pods |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.16.1](https://github.com/norwoodj/helm-docs/releases/v1.16.1)
