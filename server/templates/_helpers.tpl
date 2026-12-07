{{/* vim: set filetype=mustache: */}}
{{/*
Expand the name of the chart.
*/}}
{{- define "name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "fullname" -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "imagePullSecret" }}
{{- if .Values.imageCredentials.create -}}
{{- printf "{\"auths\": {\"%s\": {\"auth\": \"%s\"}}}" (required "A valid .Values.imageCredentials.registry entry required" .Values.imageCredentials.registry) (printf "%s:%s" (default "A valid .Values.imageCredentials.username entry" .Values.imageCredentials.username) (default "A valid .Values.imageCredentials.password entry" .Values.imageCredentials.password) | b64enc) | b64enc }}
{{- end }}
{{- end -}}

{{- define "platform" }}
{{- $platform := .Values.global.platform }}
{{- if not $platform }}
{{-   fail "A valid .Values.global.platform entry is required.\nPlease provide one of the following options: aks, eks, gke, openshift, tkg, tkgi, k8s, rancher, gs, k3s, mke" }}
{{- end }}
{{- end }}


{{/*
If .Values.serviceAccount.create set to false and .Values.serviceAccount.name not defined
Will be created serviceAccount with name "aqua-sa" - the default serviceAccount
for server chart.
Else if .Values.serviceAccount.create set to true, so will becreate serviceAccount based on
.Values.serviceAccount.name or will be generated name based on Chart Release name
*/}}
{{- define "server.serviceAccount" -}}
{{- if .Values.serviceAccount.create -}}
    {{ .Values.serviceAccount.name | default (printf "aqua-sa") }}
{{- else if not .Values.serviceAccount.create -}}
    {{ .Values.serviceAccount.name | default (printf "aqua-sa") }}
{{- end -}}
{{- end -}}

{{/*
Inject extra environment vars in the format key:value, if populated
*/}}
{{- define "server.extraEnvironmentVars" -}}
{{- if .extraEnvironmentVars -}}
{{- range $key, $value := .extraEnvironmentVars }}
{{- $k := printf "%s" $key }}
{{- if or (eq (lower $k) "http_proxy") (eq (lower $k) "https_proxy") (eq (lower $k) "no_proxy") }}
- name: {{ $k | replace "." "_" | lower | quote }}
{{- else }}
- name: {{ $k | replace "." "_" | upper | quote }}
{{- end }}
  value: {{ if or (kindIs "map" $value) (kindIs "slice" $value) }}{{ toJson $value | quote }}{{ else }}{{ $value | quote }}{{ end }}
{{- end }}
{{- end -}}
{{- end -}}

{{/*
Inject extra environment populated by secrets, if populated
*/}}
{{- define "server.extraSecretEnvironmentVars" -}}
{{- if .extraSecretEnvironmentVars -}}
{{- range .extraSecretEnvironmentVars }}
- name: {{ .envName }}
  valueFrom:
    secretKeyRef:
      name: {{ .secretName }}
      key: {{ .secretKey }}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Common labels
*/}}
{{- define "aqua.labels" -}}
helm.sh/chart: '{{ include "aqua.chart" . }}'
{{ include "aqua.template-labels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
{{- end -}}

{{/*
Common template labels
*/}}
{{- define "aqua.template-labels" -}}
app.kubernetes.io/name: "{{ template "fullname" . }}"
app.kubernetes.io/instance: {{ .Release.Name | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "aqua.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}


{{/*
Inject additional certificates as volumes if populated
*/}}
{{- define "server.additionalCertVolumes" -}}
{{- if .web.additionalCerts -}}
{{- range $i, $cert := .web.additionalCerts }}
- name: {{ $cert.secretName | quote }}
  secret:
    defaultMode: 420
    secretName: {{ $cert.secretName | quote }}
    items:
    {{- if $cert.createSecret }}
      - key: cert.pem
    {{- else }}
      - key: {{ $cert.certFile | quote }}
    {{- end }}
        path: {{ $cert.secretName }}.pem
{{- end }}
{{- end -}}
{{- end -}}

{{/*
Inject additional certificates as volumemounts if populated
*/}}
{{- define "server.additionalCertVolumeMounts" -}}
{{- if .web.additionalCerts -}}
{{- range $i, $cert := .web.additionalCerts }}
- name: {{ $cert.secretName | quote }}
  subPath: {{ $cert.secretName }}.pem
  mountPath: /etc/ssl/certs/{{ $cert.secretName }}.pem
{{- end }}
{{- end -}}
{{- end -}}

{{/*
Create web secret.
*/}}
{{- define "admin.secretName" -}}
{{- if   .Values.admin.createSecret  -}}
    {{ default (printf "%s-%s" .Release.Name "console-secrets") .Values.admin.secretName }}
{{- else  }}
     {{- .Values.admin.secretName  -}}
{{- end -}}
{{- end -}}

{{/*
Return the shared memory size for the Aqua DB container
based on env_size, unless explicitly overridden via shmSize
*/}}
{{- define "aqua.db.shmSize" -}}
{{- $defaultShm := dict "S" "64Mi" "M" "128Mi" "L" "256Mi" }}
{{- $envSize := .Values.global.db.env_size | default "S" }}
{{- $shmSize := .Values.global.db.shmSize | default (index $defaultShm $envSize) }}
{{- $shmSize | quote }}
{{- end }}

{{/*
Gateway API: apiVersion for GatewayClass and Gateway
*/}}
{{- define "aqua.gatewayAPI.apiVersion" -}}
{{- if .Values.gatewayAPI.apiVersion -}}
{{- .Values.gatewayAPI.apiVersion -}}
{{- else if .Capabilities.APIVersions.Has "gateway.networking.k8s.io/v1/Gateway" -}}
gateway.networking.k8s.io/v1
{{- else if .Capabilities.APIVersions.Has "gateway.networking.k8s.io/v1beta1/Gateway" -}}
gateway.networking.k8s.io/v1beta1
{{- else -}}
gateway.networking.k8s.io/v1
{{- end -}}
{{- end -}}

{{/*
Gateway API: apiVersion for TLSRoute (independent of gatewayAPI.apiVersion)
*/}}
{{- define "aqua.gatewayAPI.tlsRoute.apiVersion" -}}
{{- if .Values.gatewayAPI.tlsRoute.apiVersion -}}
{{- .Values.gatewayAPI.tlsRoute.apiVersion -}}
{{- else if .Capabilities.APIVersions.Has "gateway.networking.k8s.io/v1/TLSRoute" -}}
gateway.networking.k8s.io/v1
{{- else if .Capabilities.APIVersions.Has "gateway.networking.k8s.io/v1alpha3/TLSRoute" -}}
gateway.networking.k8s.io/v1alpha3
{{- else if .Capabilities.APIVersions.Has "gateway.networking.k8s.io/v1alpha2/TLSRoute" -}}
gateway.networking.k8s.io/v1alpha2
{{- else -}}
gateway.networking.k8s.io/v1
{{- end -}}
{{- end -}}

{{/*
Gateway API: port of <release>-envoy-svc, used by the Service and the TLSRoute backendRef
*/}}
{{- define "aqua.gatewayAPI.envoyServicePort" -}}8443{{- end -}}

{{/*
Gateway API: name of the Gateway the TLSRoute attaches to
*/}}
{{- define "aqua.gatewayAPI.gatewayName" -}}
{{- if .Values.gatewayAPI.gateway.create -}}
{{- .Values.gatewayAPI.gateway.name | default (printf "%s-gateway-proxy" .Release.Name) -}}
{{- else -}}
{{- required "gatewayAPI.gateway.name is required when gatewayAPI.gateway.create=false" .Values.gatewayAPI.gateway.name -}}
{{- end -}}
{{- end -}}

{{/*
Gateway API: fail fast on invalid configuration (included once, from gateway-api-tlsroute.yaml)
*/}}
{{- define "aqua.gatewayAPI.validate" -}}
{{- $g := .Values.gatewayAPI -}}
{{- if not .Values.envoy.enabled -}}
{{- fail "gatewayAPI.enabled requires envoy.enabled=true" -}}
{{- end -}}
{{- if not .Values.envoy.TLS.listener.enabled -}}
{{- fail "gatewayAPI.enabled requires envoy.TLS.listener.enabled=true: the Envoy listener certificate SAN must contain gatewayAPI.hostname" -}}
{{- end -}}
{{- $hostname := toString (required "gatewayAPI.hostname is required (DNS name Enforcers connect with)" $g.hostname) -}}
{{- if regexMatch "^[0-9.]+$|:" $hostname -}}
{{- fail "gatewayAPI.hostname must be a DNS name; TLSRoute does not accept IP addresses" -}}
{{- end -}}
{{- if or (gt (len $hostname) 253) (not (regexMatch `^[a-z0-9]([-a-z0-9]*[a-z0-9])?(\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*$` $hostname)) -}}
{{- fail "gatewayAPI.hostname must be a concrete lowercase RFC 1123 hostname (a-z, 0-9, '-', '.'; no wildcards, uppercase, underscores or trailing dot; max 253 characters)" -}}
{{- end -}}
{{- $section := toString $g.gateway.sectionName -}}
{{- if or (not $section) (gt (len $section) 253) (not (regexMatch `^[a-z0-9]([-a-z0-9]*[a-z0-9])?(\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*$` $section)) -}}
{{- fail "gatewayAPI.gateway.sectionName is required and must be a lowercase RFC 1123 name (it is the Gateway listener name)" -}}
{{- end -}}
{{- if $g.gateway.create -}}
{{- if $g.gateway.namespace -}}
{{- fail "gatewayAPI.gateway.namespace has no effect when gatewayAPI.gateway.create=true (the Gateway is created in the release namespace); unset it" -}}
{{- end -}}
{{- if not $g.gatewayClass.name -}}
{{- fail "gatewayAPI.gatewayClass.name is required when gatewayAPI.gateway.create=true" -}}
{{- end -}}
{{- $port := int (required "gatewayAPI.gateway.port is required when gatewayAPI.gateway.create=true" $g.gateway.port) -}}
{{- if or (lt $port 1) (gt $port 65535) -}}
{{- fail "gatewayAPI.gateway.port must be an integer between 1 and 65535" -}}
{{- end -}}
{{- else -}}
{{- if $g.gatewayClass.create -}}
{{- fail "gatewayAPI.gatewayClass.create=true has no effect when gatewayAPI.gateway.create=false (no Gateway would use it); set it to false" -}}
{{- end -}}
{{- if $g.gateway.port -}}
{{- fail "gatewayAPI.gateway.port has no effect when gatewayAPI.gateway.create=false (the shared Gateway defines the port); unset it" -}}
{{- end -}}
{{- end -}}
{{- end -}}


