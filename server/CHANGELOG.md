# Changelog
All notable changes to this project will be documented in this file.

## 2022.4.38 (Dec 2nd, 2026)
* SLK-155243 Add global.forensicStorage for self-hosted forensic artifact storage (bucket, region, endpoint, addressing, CA bundle and credentials) on the Console, the Gateway and Envoy (SLK-129250)
* SLK-155243 Fix web.extraVolumeMounts rendering at a different indentation from the other volumeMounts, which produced invalid YAML when combined with any of them (SLK-129250)

## 2022.4.37 (Nov 11th, 2026)
* SLK-149142 Add web.terminatedContainers values for the Console terminated-container retention env vars (SLK-133183)

## 2022.4.36 (May 4th, 2026)
* SAAS-31561 | Add variables to support CSP Kerberos connection to Postgres

## 2022.4.35 (Mar 4th, 2026)
* Support Ingress spec IngressClassName on server/web-ingress.yaml - [#719](https://github.com/aquasecurity/aqua-helm/issues/719)

## 2022.4.34 (Aug 25th, 2025)
* SLK-99523 Adding DB Upgrade Job image pull policy attachement enforcement - [#987](https://github.com/aquasecurity/aqua-helm/issues/987)

## 2022.4.33 (Aug 25th, 2025)
* DEVOPS-1809 Update chart dependency for gateway 2022.4.17 in server - [#986](https://github.com/aquasecurity/aqua-helm/issues/986)

## 2022.4.32 (Aug 18th, 2025)
* SLK-99711 Adding DB Upgrade Job annotations

## 2022.4.31 (Aug 17th, 2025)
* SLK-95693 Server chart to support lowercase proxy variables

## 2022.4.30 (Aug 11th, 2025)
* DEVOPS-1763 Update chart dependency for gateway 2022.4.15 in server - [#968](https://github.com/aquasecurity/aqua-helm/issues/968)

## 2022.4.29 (Aug 10th, 2025)
* SLK-99202 Adding conditional imagePullSecret attachement - [#963](https://github.com/aquasecurity/aqua-helm/issues/963)

## 2022.4.28 (Jun 5th, 2025)
* Add dynamic /dev/shm sizing based on env_size - [#937](https://github.com/aquasecurity/aqua-helm/issues/937)

## 2022.4.27 (Oct 15th, 2024)
* wrap AQUA_PUBSUB_DBPASSWORD env var with if statement of active-active cluster enabled env variable in job-check-db-upgrade job (SLK-86284)

## 2022.4.26 (Jul 29th, 2024)
* Fix 'volumes' & 'volumeMounts' indentation in job-check-db-upgrade job (SLK-83783)
* Add AQUA_PUBSUB_DBPASSWORD env variable in job-check-db-upgrade job (SLK-84299)

## 2022.4.25 (Jul 26th, 2024)
* Fix indentation and formatting for external DB - [#790](https://github.com/aquasecurity/aqua-helm/pull/790)

## 2022.4.24 (Apr 16th, 2024)
* Fixed a bug in the database password value references, that linked to wrong, non exitend values
* Fixed some typos and formatting style related aspects

## 2022.4.23 (Dec 24th, 2023)
* Add support for ArgoCD deployment - [#799](https://github.com/aquasecurity/aqua-helm/issues/799)
* Immutable Secrets - Preventing changes to the data of an existing Secret (DB)

## 2022.4.22 (Dec 10th, 2023)
* Fix indentation and formatting for external DB - [#790](https://github.com/aquasecurity/aqua-helm/issues/790) 
* Fix envoy configuration

## 2022.4.21 (Dec 5 th, 2023)
* Allow the API version of PodDisruptionBudget to be overridden [#807](https://github.com/aquasecurity/aqua-helm/pull/807)

## 2022.4.20 (Nov 9th, 2023)
* Fix db crashing during the helm upgrade

## 2022.4.19 (Sep 21st, 2023)
* Update pre-upgrade hook to support mtls with external DB
* Update server deployment for extra volumes / volumemounts - PR[#776](https://github.com/aquasecurity/aqua-helm/pull/776)

## 2022.4.18 (Jun 30th, 2023)
* Fix openshift scc

## 2022.4.17 (Jun 27th, 2023)
* Add vault agent injection support for db secrets

## 2022.4.16 (May 28, 2023)
* Add support for external web secret

## 2022.4.15 (May 16, 2023)
* Add support appProtocol in helm for L7 LB
* Add NodeSelectors to check-db-upgrade job
* Add namespace definition to check-db-upgrade job
* Fix API version check for ingress

## 2022.4.14 (Apr 10th, 2023)
* Add securitycontext for job check-db-upgrade - Issue [#726](https://github.com/aquasecurity/aqua-helm/issues/726)
* Update gateway chart version to `2022.4.12`

## 2022.4.13 (Mar 6th, 2023)
* Add support policy/v1beta1 and policy/v1 based on cluster version
* Add option to add annotation to the gateway serviceAccount

## 2022.4.12 (Feb 7th, 2023)
* Allow the ApiVersion of the Ingress to be specified via values.yaml

## 2022.4.11 (Jan 16th, 2023)
* Added support for Init containers and sidecar containers.

## 2022.4.10 (Dec 6th, 2022)
* Fix labels in the pre-upgrade hook job

## 2022.4.9 (Dec 1st, 2022)
* Add pre-upgrade hook job, to fail the upgrade if the DB upgrade is detected to fail.

## 2022.4.8 (Oct 31st, 2022)
* Fix Cluster Role Binding SA name

## 2022.4.7 (Oct 14th, 2022)
* Fix external DB certificate mounts in mtls connection

## 2022.4.6 (Sep 19th, 2022)
* Add support to switch rbac creation in server chart

## 2022.4.5 (Aug 22nd, 2022)
* Fix gateway serviceaccount naming in custom namespace deployment - PR [#641](https://github.com/aquasecurity/aqua-helm/pull/641)

## 2022.4.4 ( Aug 12th, 2022)
* Fix mTLS config between external DB and server/gateway
* Update documentation

## 2022.4.3 ( Jul 6th, 2022 )
* Support to load to db certs for external DB - PR fix [#493](https://github.com/aquasecurity/aqua-helm/issues/493)

## 2022.4.2 ( June 8th, 2022 )
* Add PSP support in rbac for backward compatibility - issue [#606](https://github.com/aquasecurity/aqua-helm/issues/606)
* Fix hard-coded serviceaccount name to dynamic - issue [#605](https://github.com/aquasecurity/aqua-helm/issues/605)

## 2022.4.1 ( May 18th, 2022 )
* Rename RoleBinding to ClusterRole vmware-system-privileged if platform=tkg
* Separate db volume size

## 2022.4.0 ( Apr 4th, 2022)
* Init commit

