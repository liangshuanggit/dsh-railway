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
PORT="${PORT:-3080}"
if [ -n "${RAILWAY_PUBLIC_DOMAIN:-}" ]; then
  exec dsh --profile web --no-open --host "$HOST_IP" --port "$PORT" --public-url "https://$RAILWAY_PUBLIC_DOMAIN/" --trusted-host "$RAILWAY_PUBLIC_DOMAIN"
else
  exec dsh --profile web --no-open --host "$HOST_IP" --port "$PORT"
fi
