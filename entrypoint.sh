#!/bin/sh
set -eu
mkdir -p "$DSH_HOME" /app/workspace
cat > "$DSH_HOME/settings.yaml" <<'YAML'
llm-pi-ai:
  providers:
    qiniu:
      api: openai-completions
      baseURL: https://api.qnaigc.com/v1
      apiKeyEnv: QINIU_API_KEY
      models:
        - id: qiniu/conatus-free
          name: Qiniu Conatus
agent-default-model:
  provider: qiniu
  model: qiniu/conatus-free
YAML
cd /app/workspace
HOST_IP=$(hostname -I | tr ' ' '\n' | grep -E '^[0-9]+\.' | head -1); [ -n "$HOST_IP" ] || HOST_IP=$(hostname -i | awk '{print $1}')
if [ -n "${RAILWAY_PUBLIC_DOMAIN:-}" ]; then
  dsh --profile web --no-open --host 127.0.0.1 --port 3080 --public-url "https://$RAILWAY_PUBLIC_DOMAIN/" --trusted-host "$RAILWAY_PUBLIC_DOMAIN" > /app/dsh.log 2>&1 &
else
  dsh --profile web --no-open --host 127.0.0.1 --port 3080 > /app/dsh.log 2>&1 &
fi
exec node /app/proxy.js
