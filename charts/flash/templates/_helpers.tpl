{{/* vim: set filetype=mustache: */}}
{{/*
Expand the name of the chart.
*/}}
{{- define "flash.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified api name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "galoy.api.fullname" -}}
{{- default "api" .Values.galoy.api.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified admin name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "galoy.admin.fullname" -}}
{{- default "graphql-admin" .Values.galoy.admin.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified websocket name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "galoy.websocket.fullname" -}}
{{- default "websocket" .Values.galoy.websocket.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "galoy.ibex.webhook.fullname" -}}
{{- default "ibex-webhook" .Values.galoy.ibex.webhook.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "galoy.bridge.webhook.fullname" -}}
{{- default "bridge-webhook" .Values.galoy.bridge.webhook.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "galoy.fygaro.webhook.fullname" -}}
{{- default "fygaro-webhook" .Values.galoy.fygaro.webhook.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified exporter name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "galoy.exporter.fullname" -}}
{{- default "exporter" .Values.galoy.exporter.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified trigger name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "galoy.trigger.fullname" -}}
{{- default "trigger" .Values.galoy.trigger.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
CronJob name
*/}}
{{- define "galoy.cron.jobname" -}}
{{- printf "%s-cronjob" .Release.Name -}}
{{- end -}}

{{/*
Balance Notification CronJob name
*/}}
{{- define "galoy.balanceNotificationCron.jobname" -}}
{{- printf "%s-balance-notif" .Release.Name -}}
{{- end -}}

{{/*
Bridge Funds Requests CronJob name
*/}}
{{- define "galoy.bridgeFundsRequestsCron.jobname" -}}
{{- printf "%s-bridge-funds-requests" .Release.Name -}}
{{- end -}}

{{/*
Mongo Backup CronJob name
*/}}
{{- define "galoy.mongoBackupCron.jobname" -}}
{{- printf "%s-mongo-backup" .Release.Name -}}
{{- end -}}

{{/*
Migration Job name
*/}}
{{- define "galoy.migration.jobname" -}}
{{- printf "%s-mongodb-migrate-%d" .Release.Name .Release.Revision -}}
{{- end -}}

{{/*
Init container that holds a pod back for position * galoy.startupStaggerSeconds,
so the backend services don't all start in the same second. Every pod waits for
the same migration Job, so without it they start together and need about twice
their settled memory at once. Renders nothing at the default of 0.
*/}}
{{- define "galoy.startupStagger" -}}
{{- $delay := mul .position (int .root.Values.galoy.startupStaggerSeconds) -}}
{{- if gt $delay 0 -}}
- name: startup-stagger
  image: "groundnuty/k8s-wait-for:v1.5.1"
  command: ["sleep", {{ $delay | quote }}]
{{- end -}}
{{- end -}}

{{/*
Pre-Migration Job name
*/}}
{{- define "galoy.preMigration.jobname" -}}
{{- printf "%s-pre-mongodb-migrate-%d" .Release.Name .Release.Revision -}}
{{- end -}}

{{/*
Config name
*/}}
{{- define "galoy.config.name" -}}
{{- printf "%s-config" .Release.Name -}}
{{- end -}}

{{/*
Return Galoy environment variables for MongoDB configuration
*/}}
{{- define "galoy.mongodb.env" -}}
- name: MONGODB_CON
  valueFrom:
    secretKeyRef:
      name: {{ .Values.mongodb.auth.connectionStringExistingSecret }}
      key: mongodb-con
{{ if eq .Values.mongodb.architecture "replicaset" }}
- name: MONGODB_ADDRESS
  value: "{{ range until (.Values.mongodb.replicaCount | int) }}
  {{- printf "%s-mongodb-%d.%s-mongodb-headless" $.Release.Name . $.Release.Name -}}
  {{- if lt . (sub $.Values.mongodb.replicaCount 1 | int) -}},{{- end -}}
  {{ end }}"
- name: MONGODB_USER
  value: {{ index .Values.mongodb.auth.usernames 0 | quote }}
- name: MONGODB_PASSWORD
  valueFrom:
    secretKeyRef:
      name: {{ .Values.mongodb.auth.existingSecret }}
      key: mongodb-passwords
{{ else if eq .Values.mongodb.architecture "standalone" }}
- name: MONGODB_ADDRESS
  value: {{ printf "%s-mongodb" .Release.Name | quote }}
- name: MONGODB_USER
  value: {{ index .Values.mongodb.auth.usernames 0 | quote }}
- name: MONGODB_PASSWORD
  valueFrom:
    secretKeyRef:
      name: {{ .Values.mongodb.auth.existingSecret }}
      key: mongodb-passwords
{{ end }}
{{- end -}}

{{/*
Return Galoy environment variables for LND 1 configuration
*/}}
{{- define "galoy.lnd1.env" -}}
- name: LND1_DNS
  value: {{ .Values.galoy.lnd1.dns | quote }}
- name: LND1_MACAROON
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.lnd1.credentialsExistingSecret.name }}
      key: {{ .Values.galoy.lnd1.credentialsExistingSecret.macaroon_key }}
- name: LND1_TLS
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.lnd1.credentialsExistingSecret.name }}
      key: {{ .Values.galoy.lnd1.credentialsExistingSecret.tls_key }}
- name: LND1_PUBKEY
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.lnd1.pubkeyExistingSecret.name }}
      key: {{ .Values.galoy.lnd1.pubkeyExistingSecret.key }}
{{ if .Values.loop.enabled }}
- name: LND1_LOOP_MACAROON
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.lnd1.loopCredentialsExistingSecret.name }}
      key: {{ .Values.galoy.lnd1.loopCredentialsExistingSecret.macaroon_key }}
- name: LND1_LOOP_TLS
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.lnd1.loopCredentialsExistingSecret.name }}
      key: {{ .Values.galoy.lnd1.loopCredentialsExistingSecret.tls_key }}
{{ end }}
{{- end -}}

{{/*
Return Galoy environment variables for LND 2 configuration
*/}}
{{- define "galoy.lnd2.env" -}}
- name: LND2_DNS
  value: {{ .Values.galoy.lnd2.dns | quote }}
- name: LND2_MACAROON
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.lnd2.credentialsExistingSecret.name }}
      key: {{ .Values.galoy.lnd2.credentialsExistingSecret.macaroon_key }}
- name: LND2_TLS
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.lnd2.credentialsExistingSecret.name }}
      key: {{ .Values.galoy.lnd2.credentialsExistingSecret.tls_key }}
- name: LND2_PUBKEY
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.lnd2.pubkeyExistingSecret.name }}
      key: {{ .Values.galoy.lnd2.pubkeyExistingSecret.key }}
{{ if .Values.loop.enabled }}
- name: LND2_LOOP_MACAROON
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.lnd2.loopCredentialsExistingSecret.name }}
      key: {{ .Values.galoy.lnd2.loopCredentialsExistingSecret.macaroon_key }}
- name: LND2_LOOP_TLS
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.lnd2.loopCredentialsExistingSecret.name }}
      key: {{ .Values.galoy.lnd2.loopCredentialsExistingSecret.tls_key }}
{{ end }}
{{- end -}}

{{/*
Define kratos env vars
*/}}
{{- define "galoy.kratos.env" -}}
- name: KRATOS_MASTER_USER_PASSWORD
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.kratos.existingSecret.name }}
      key: {{ .Values.galoy.kratos.existingSecret.master_user_password }}
- name: KRATOS_CALLBACK_API_KEY
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.kratos.existingSecret.name }}
      key: {{ .Values.galoy.kratos.existingSecret.callback_api_key }}
- name: KRATOS_PG_CON
  valueFrom:
    secretKeyRef:
      name: {{ .Values.kratos.secret.nameOverride | default "flash-kratos" }}
      key: dsn
- name: KRATOS_PUBLIC_API
  value: {{ .Values.galoy.kratos.publicApiUrl | quote }}
- name: KRATOS_ADMIN_API
  value: {{ .Values.galoy.kratos.adminApiUrl | quote }}
{{- end -}}

{{- define "galoy.bria.env" -}}
- name: BRIA_HOST
  value: {{ .Values.galoy.bria.host | quote }}
- name: BRIA_PORT
  value: {{ .Values.galoy.bria.port | quote }}
- name: BRIA_API_KEY
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.bria.apiKeyExistingSecret.name | quote }}
      key: {{ .Values.galoy.bria.apiKeyExistingSecret.key | quote }}
{{- end -}}

{{- define "galoy.ibex.env" -}}
- name: IBEX_URL
  value: {{ .Values.galoy.ibex.url | quote }}
{{/*
  IBEX_EMAIL / IBEX_PASSWORD were removed: the app reads IBEX credentials from
  the config file (ibex.clientId / ibex.clientSecret in custom.yaml), not env,
  and the ibex-auth secret was migrated to client-id/client-secret keys — the
  old api-email/api-password keys no longer exist, so referencing them made
  kubelet fail every pod with CreateContainerConfigError.
*/}}
- name: IBEX_LISTENER_HOST
  value: {{ .Values.galoy.ibex.listenerHost | quote }}
- name: IBEX_WEBHOOK_SECRET
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.ibex.authExistingSecret.name | quote }}
      key: {{ .Values.galoy.ibex.authExistingSecret.webhook_secret_key | quote }}
{{- end -}}

{{/*
Return Galoy environment variables for Redis configuration
*/}}
{{- define "galoy.redis.env" -}}
- name: REDIS_MASTER_NAME
  value: {{ .Values.redis.sentinel.masterSet | quote }}
- name: REDIS_PASSWORD
  valueFrom:
    secretKeyRef:
      name: {{ .Values.redis.auth.existingSecret | quote }}
      key: {{ .Values.redis.auth.existingSecretPasswordKey | quote }}
{{ range until (.Values.redis.replica.replicaCount | int) }}
- name: {{ printf "REDIS_%d_DNS" . }}
  value: {{ printf "%s-redis-node-%d.%s-redis-headless" $.Release.Name . $.Release.Name | quote }}
{{ end }}
{{- end -}}

{{/*
Return Galoy environment variables for Twilio
*/}}
{{- define "galoy.twilio.env" -}}
- name: TWILIO_VERIFY_SERVICE_ID
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.twilioExistingSecret.name }}
      key: {{ .Values.galoy.twilioExistingSecret.verify_service_id }}
- name: TWILIO_ACCOUNT_SID
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.twilioExistingSecret.name }}
      key: {{ .Values.galoy.twilioExistingSecret.account_sid_key }}
- name: TWILIO_AUTH_TOKEN
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.twilioExistingSecret.name }}
      key: {{ .Values.galoy.twilioExistingSecret.auth_token_key }}
{{- end -}}

{{/*
Return Galoy environment variables for the WhatsApp Baileys wa-bridge.
The api reads WA_BRIDGE_URL + WA_BRIDGE_SECRET straight from process.env
(not the yaml config); when both are set, WhatsApp sends route through the
bridge's authed POST /send instead of Twilio. The include site gates on
galoy.waBridge.url so an unset url injects nothing (Twilio fallback).
*/}}
{{- define "galoy.waBridge.env" -}}
- name: WA_BRIDGE_URL
  value: {{ .Values.galoy.waBridge.url | quote }}
- name: WA_BRIDGE_SECRET
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.waBridge.existingSecret.name }}
      key: {{ .Values.galoy.waBridge.existingSecret.send_token_key }}
{{- end -}}

{{/*
Return Galoy environment variables for DO Spaces
*/}}
{{- define "galoy.doSpaces.env" -}}
- name: DO_SPACES_ENDPOINT
  value: {{ .Values.galoy.doSpaces.endpoint | quote }}
- name: DO_SPACES_REGION
  value: {{ .Values.galoy.doSpaces.region | quote }}
- name: DO_SPACES_BUCKET
  value: {{ .Values.galoy.doSpaces.bucket | quote }}
- name: DO_SPACES_ACCESS_KEY
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.doSpacesExistingSecret.name }}
      key: {{ .Values.galoy.doSpacesExistingSecret.access_key }}
- name: DO_SPACES_SECRET_KEY
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.doSpacesExistingSecret.name }}
      key: {{ .Values.galoy.doSpacesExistingSecret.secret_key }}
{{- end -}}

{{/*
Return Galoy environment variables for Geetest
*/}}
{{- define "galoy.geetest.env" -}}
- name: GEETEST_ID
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.geetestExistingSecret.name }}
      key: {{ .Values.galoy.geetestExistingSecret.id_key }}
- name: GEETEST_KEY
  valueFrom:
    secretKeyRef:
      name: {{ .Values.galoy.geetestExistingSecret.name }}
      key: {{ .Values.galoy.geetestExistingSecret.secret_key }}
{{- end -}}

{{/* API address allocation and webhook matching must use the same policy. */}}
{{- define "galoy.posUsdtCheckout.env" -}}
{{- with .Values.galoy.posUsdtCheckout }}
{{- if .enabled }}
{{- if not (or .minLevel .receiveWallets) }}
{{- fail "galoy.posUsdtCheckout requires a minLevel or receiveWallets when enabled" }}
{{- end }}
{{- if and .minLevel (not (has (toString .minLevel) (list "1" "2" "3"))) }}
{{- fail "galoy.posUsdtCheckout.minLevel must be 1, 2 or 3" }}
{{- end }}
- name: POS_USDT_CHECKOUT_ENABLED
  value: "true"
{{- if .pauseNew }}
- name: POS_USDT_PAUSE_NEW_CHECKOUTS
  value: "true"
{{- end }}
{{- with .minLevel }}
- name: POS_USDT_MIN_LEVEL
  value: {{ . | quote }}
{{- end }}
{{- with .receiveWallets }}
- name: POS_USDT_RECEIVE_WALLETS
  value: {{ join "," . | quote }}
{{- end }}
{{- with .maxAmountMinor }}
{{- $limit := int64 . }}
{{- if or (lt $limit 1) (gt $limit 2000000000) (ne (float64 $limit) (float64 .)) }}
{{- fail "galoy.posUsdtCheckout.maxAmountMinor must be a whole number of cents between 1 and 2000000000" }}
{{- end }}
- name: POS_USDT_MAX_AMOUNT_MINOR
  value: {{ $limit | quote }}
{{- end }}
{{- end }}
{{- end }}
{{- end }}

{{/* Used only by the receipt API and the USDT worker. */}}
{{- define "galoy.posUsdtStatus.env" -}}
{{- $cfg := .Values.galoy.posUsdtCheckout }}
{{- if and (or $cfg.ethereum.enabled $cfg.live.enabled) (not $cfg.enabled) }}
{{- fail "USDT detection and Live Activities require checkout to be enabled" }}
{{- end }}
{{- include "galoy.usdtEthereum.env" . | nindent 0 }}
{{- with $cfg.live }}
{{- $mobile := .mobile | default dict }}
{{- if and $mobile.enrollmentEnabled (not $mobile.enabled) }}
{{- fail "Flash Mobile enrollment requires Flash Mobile worker delivery" }}
{{- end }}
{{- if $mobile.enabled }}
{{- if not .enabled }}
{{- fail "Flash Mobile USDT updates require the USDT Live Activity worker" }}
{{- end }}
{{- if or (empty $mobile.apnsExistingSecret) (eq $mobile.apnsExistingSecret .apnsExistingSecret) }}
{{- fail "Set a separate Flash Mobile APNs secret for the USDT worker" }}
{{- end }}
{{- end }}
{{- if .enabled }}
{{- if not (has .environment (list "sandbox" "production")) }}{{ fail "Select a USDT APNs environment" }}{{ end }}
{{- if ne $.Values.galoy.config.ibex.environment .environment }}
{{- fail "USDT requires matching IBEX and APNs environments" }}
{{- end }}
{{- if eq .environment "production" }}
{{- if or (ne .scope "https://api.flashapp.me/graphql") (ne .topic "com.flash.pos.push-type.liveactivity") }}
{{- fail "Production USDT requires the Flash production scope and store APNs topic" }}
{{- end }}
{{- else if or (eq .scope "https://api.flashapp.me/graphql") (eq .topic "com.flash.pos.push-type.liveactivity") }}
{{- fail "Sandbox USDT cannot use the Flash production scope or store APNs topic" }}
{{- end }}
- name: POS_USDT_LIVE_UPDATES_ENABLED
  value: "true"
- name: POS_USDT_LIVE_SCOPES
  value: {{ required "Set the USDT API scope" .scope | quote }}
- name: POS_USDT_LIVE_APNS_ENVIRONMENT
  value: {{ .environment | quote }}
- name: POS_USDT_LIVE_TOKEN_KEYS
  valueFrom:
    secretKeyRef:
      name: {{ required "Set the USDT token encryption secret" .ringExistingSecret | quote }}
      key: keyring
{{- end }}
{{- end }}
{{- end -}}


{{/* Signed settlement workers need only the provider config used by this process. */}}
{{- define "galoy.usdtWorker.config" -}}
{{- $ibex := .Values.galoy.config.ibex -}}
# The shared config validator also loads settings for unused clients.
admin_accounts: [{role: bankowner, phone: "unused"}]
exchangeRates: {USD: {JMD: {bid: 1, ask: 1}}}
cashout: {enabled: false, email: {to: "", from: "", subject: ""}, fee: 0, duration: 0, minimum: {amount: 0, currency: USD}, maximum: {amount: 0, currency: USD}, accountLevel: 0}
bridge:
  enabled: false
  apiKey: unused
  baseUrl: "http://127.0.0.1:1"
  developerFeePercent: 0
  webhook: {port: 1, publicKeys: {kyc: "", deposit: "", transfer: "", external_account: ""}, timestampSkewMs: 0}
ibex:
  mock: false
  clientId: {{ required "Missing IBEX client ID for the USDT worker" $ibex.clientId | quote }}
  clientSecret: {{ required "Missing IBEX client secret for the USDT worker" $ibex.clientSecret | quote }}
  environment: {{ required "Missing IBEX environment" $ibex.environment | quote }}
  webhook:
    hub:
      publicKey: {{ required "Missing signed IBEX transaction verifier" $ibex.webhook.hub.publicKey | quote }}
{{- end }}

{{/* Share the established Ethereum observer without the receipt delivery credentials. */}}
{{- define "galoy.usdtEthereum.env" -}}
{{- $cfg := .Values.galoy.posUsdtCheckout }}
{{- if $cfg.ethereum.enabled }}
- name: POS_USDT_ETH_DETECTION_ENABLED
  value: "true"
- name: POS_USDT_ETH_RPC_URL
  valueFrom:
    secretKeyRef:
      name: {{ required "Set the USDT Ethereum RPC secret" $cfg.ethereum.rpcExistingSecret | quote }}
      key: url
{{- end }}
{{- end }}

{{/* Secret keys are relative to USDT_SEND_. They cannot override unrelated app settings. */}}
{{- define "galoy.usdtSend.policy" -}}
{{- with .Values.galoy.usdtSend.policyExistingSecret }}
envFrom:
- prefix: USDT_SEND_
  secretRef:
    name: {{ . | quote }}
{{- end }}
{{- end }}
