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
Forensic artifact storage: the routing values, as plain environment variables.
Shared by the console and the gateway; the Envoy container is deliberately not given these.
*/}}
{{- define "aqua.forensicStorage.env" -}}
{{- $fs := (.Values.global).forensicStorage | default dict -}}
{{- if $fs.enabled -}}
{{- $creds := $fs.credentials | default dict -}}
{{- $pathStyleSet := and (not (kindIs "invalid" $fs.forcePathStyle)) (ne (toString $fs.forcePathStyle) "") -}}
{{- $tlsVerifySet := and (not (kindIs "invalid" $fs.tlsVerify)) (ne (toString $fs.tlsVerify) "") -}}
{{- $custom := or $fs.endpoint (($fs.caBundle).secretName) $pathStyleSet $tlsVerifySet -}}
{{- if and $custom (not $fs.region) -}}
{{- fail "global.forensicStorage.region is required once endpoint, caBundle, forcePathStyle or tlsVerify is set: the Console and the Gateway refuse to start without it" -}}
{{- end -}}
{{- $mode := $creds.mode | default "role" -}}
{{- if not (has $mode (list "role" "file" "accessKey")) -}}
{{- fail (printf "global.forensicStorage.credentials.mode must be role, file or accessKey, got %q" $mode) -}}
{{- end -}}
- name: AQUA_CENTRAL_BUCKET_NAME
  value: {{ required "global.forensicStorage.bucket is required when forensic storage is enabled" $fs.bucket | quote }}
{{- if $fs.region }}
- name: AQUA_PLATFORM_REGION
  value: {{ $fs.region | quote }}
{{- end }}
{{- if $fs.regionalEndpoint }}
- name: AWS_S3_US_EAST_1_REGIONAL_ENDPOINT
  value: {{ $fs.regionalEndpoint | quote }}
{{- end }}
{{- if $fs.endpoint }}
- name: AQUA_S3_ENDPOINT_URL
  value: {{ $fs.endpoint | quote }}
{{- end }}
{{- if and (not (kindIs "invalid" $fs.forcePathStyle)) (ne (toString $fs.forcePathStyle) "") }}
- name: AQUA_S3_FORCE_PATH_STYLE
  value: {{ $fs.forcePathStyle | quote }}
{{- end }}
{{- if and (not (kindIs "invalid" $fs.tlsVerify)) (ne (toString $fs.tlsVerify) "") }}
- name: AQUA_S3_TLS_VERIFY
  value: {{ $fs.tlsVerify | quote }}
{{- end }}
{{- if (($fs.caBundle).secretName) }}
- name: AQUA_S3_CA_BUNDLE
  value: {{ printf "%s/%s" (($fs.caBundle).mountPath | default "/etc/aqua/forensic-ca") (($fs.caBundle).fileName | default "ca.pem") | quote }}
{{- end }}
{{- if eq ($creds.mode | default "role") "file" }}
- name: AWS_SHARED_CREDENTIALS_FILE
  value: {{ printf "%s/%s" ($creds.mountPath | default "/etc/aqua/forensic-credentials") ($creds.fileName | default "credentials") | quote }}
{{- else if eq ($creds.mode | default "role") "accessKey" }}
- name: AWS_ACCESS_KEY_ID
  valueFrom:
    secretKeyRef:
      name: {{ required "global.forensicStorage.credentials.secretName is required for credential mode accessKey" $creds.secretName }}
      key: {{ $creds.accessKeyIdKey | default "aws_access_key_id" }}
- name: AWS_SECRET_ACCESS_KEY
  valueFrom:
    secretKeyRef:
      name: {{ required "global.forensicStorage.credentials.secretName is required for credential mode accessKey" $creds.secretName }}
      key: {{ $creds.secretAccessKeyKey | default "aws_secret_access_key" }}
{{- end }}
{{- end -}}
{{- end -}}

{{/*
Forensic artifact storage: the credentials file and CA bundle volumes.
*/}}
{{- define "aqua.forensicStorage.volumes" -}}
{{- $fs := (.Values.global).forensicStorage | default dict -}}
{{- if $fs.enabled -}}
{{- $creds := $fs.credentials | default dict -}}
{{- if eq ($creds.mode | default "role") "file" }}
- name: aqua-forensic-credentials
  secret:
    defaultMode: 0400
    secretName: {{ required "global.forensicStorage.credentials.secretName is required for credential mode file" $creds.secretName }}
    items:
    - key: {{ $creds.secretKey | default "credentials" }}
      path: {{ $creds.fileName | default "credentials" }}
{{- end }}
{{- if (($fs.caBundle).secretName) }}
- name: aqua-forensic-ca
  secret:
    defaultMode: 420
    secretName: {{ ($fs.caBundle).secretName }}
    items:
    - key: {{ ($fs.caBundle).secretKey | default "ca.pem" }}
      path: {{ ($fs.caBundle).fileName | default "ca.pem" }}
{{- end }}
{{- end -}}
{{- end -}}

{{/*
Forensic artifact storage: the matching volume mounts.
*/}}
{{- define "aqua.forensicStorage.volumeMounts" -}}
{{- $fs := (.Values.global).forensicStorage | default dict -}}
{{- if $fs.enabled -}}
{{- $creds := $fs.credentials | default dict -}}
{{- if eq ($creds.mode | default "role") "file" }}
- name: aqua-forensic-credentials
  mountPath: {{ $creds.mountPath | default "/etc/aqua/forensic-credentials" }}
  readOnly: true
{{- end }}
{{- if (($fs.caBundle).secretName) }}
- name: aqua-forensic-ca
  mountPath: {{ ($fs.caBundle).mountPath | default "/etc/aqua/forensic-ca" }}
  readOnly: true
{{- end }}
{{- end -}}
{{- end -}}

{{/*
Forensic artifact storage: the routing half. Envoy gets these and nothing else - it forwards a PUT
the gateway already signed and signs nothing itself, so it needs no credentials.
*/}}
{{- define "aqua.forensicStorage.routingEnv" -}}
{{- $fs := (.Values.global).forensicStorage | default dict -}}
{{- if $fs.enabled -}}
- name: AQUA_CENTRAL_BUCKET_NAME
  value: {{ required "global.forensicStorage.bucket is required when forensic storage is enabled" $fs.bucket | quote }}
{{- if $fs.region }}
- name: AQUA_PLATFORM_REGION
  value: {{ $fs.region | quote }}
{{- end }}
{{- if $fs.endpoint }}
- name: AQUA_S3_ENDPOINT_URL
  value: {{ $fs.endpoint | quote }}
{{- end }}
{{- if and (not (kindIs "invalid" $fs.forcePathStyle)) (ne (toString $fs.forcePathStyle) "") }}
- name: AQUA_S3_FORCE_PATH_STYLE
  value: {{ $fs.forcePathStyle | quote }}
{{- end }}
{{- if and (not (kindIs "invalid" $fs.tlsVerify)) (ne (toString $fs.tlsVerify) "") }}
- name: AQUA_S3_TLS_VERIFY
  value: {{ $fs.tlsVerify | quote }}
{{- end }}
{{- if $fs.regionalEndpoint }}
- name: AWS_S3_US_EAST_1_REGIONAL_ENDPOINT
  value: {{ $fs.regionalEndpoint | quote }}
{{- end }}
{{- if (($fs.caBundle).secretName) }}
- name: AQUA_S3_CA_BUNDLE
  value: {{ printf "%s/%s" (($fs.caBundle).mountPath | default "/etc/aqua/forensic-ca") (($fs.caBundle).fileName | default "ca.pem") | quote }}
{{- end }}
{{- end -}}
{{- end -}}

{{/*
Forensic artifact storage: the CA bundle volume, which Envoy needs too because it verifies the
upstream certificate itself.
*/}}
{{- define "aqua.forensicStorage.caVolume" -}}
{{- $fs := (.Values.global).forensicStorage | default dict -}}
{{- if and $fs.enabled (($fs.caBundle).secretName) }}
- name: aqua-forensic-ca
  secret:
    defaultMode: 420
    secretName: {{ ($fs.caBundle).secretName }}
    items:
    - key: {{ ($fs.caBundle).secretKey | default "ca.pem" }}
      path: {{ ($fs.caBundle).fileName | default "ca.pem" }}
{{- end }}
{{- end -}}

{{- define "aqua.forensicStorage.caVolumeMount" -}}
{{- $fs := (.Values.global).forensicStorage | default dict -}}
{{- if and $fs.enabled (($fs.caBundle).secretName) }}
- name: aqua-forensic-ca
  mountPath: {{ ($fs.caBundle).mountPath | default "/etc/aqua/forensic-ca" }}
  readOnly: true
{{- end }}
{{- end -}}
