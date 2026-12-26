#!/bin/sh
set -eu
# Persistent volume at /data: sessions (DSH_HOME) and workspace survive redeploys.
mkdir -p /data/.dsh /data/workspace
if [ ! -e /data/.dsh/.seeded ]; then cp -a /app/dsh-seed/. /data/.dsh/ 2>/dev/null || true; touch /data/.dsh/.seeded; fi
if [ ! -e /data/workspace/.seeded ]; then cp -a /app/workspace-seed/. /data/workspace/ 2>/dev/null || true; touch /data/workspace/.seeded; fi
rm -rf /app/.dsh /app/workspace
ln -s /data/.dsh /app/.dsh
ln -s /data/workspace /app/workspace
mkdir -p "$DSH_HOME" /app/workspace
count=$(cat /data/boot-count 2>/dev/null || echo 0); count=$((count+1)); echo "$count" > /data/boot-count; echo "PERSIST-BOOT-COUNT=$count"
cat > "$DSH_HOME/settings.yaml" <<'YAML'
llm-pi-ai:
  providers:
    sybil:
      api: openai-completions
      baseURL: https://api.hub.sybil.com/v1
      apiKeyEnv: SYBIL_API_KEY
      models:
        - id: deepseek-ai/DeepSeek-V4.1-Flash-1214
          name: Sybil DeepSeek V4.1 Flash 1214
          contextWindow: 262144
          maxTokens: 65536
    agnes:
      api: openai-completions
      baseURL: https://apihub.agnes-ai.com/v1
      apiKeyEnv: AGNES_API_KEY
      models:
        - id: agnes-3.0-flash
          name: Agnes 3.0 Flash
          contextWindow: 262144
          maxTokens: 65536
    qiniu:
      api: openai-completions
      baseURL: https://api.qnaigc.com/v1
      apiKeyEnv: QINIU_API_KEY
      models:
        - id: qiniu/conatus-free
          name: Qiniu Conatus
          contextWindow: 1000000
          maxTokens: 65536
agent-default-model:
  provider: sybil
  model: deepseek-ai/DeepSeek-V4.1-Flash-1214
YAML
cd /app/workspace
: > /app/dsh.log
(
  while true; do
    if [ -n "${RAILWAY_PUBLIC_DOMAIN:-}" ]; then
      dsh --profile web --no-open --host 127.0.0.1 --port 3080 --public-url "https://$RAILWAY_PUBLIC_DOMAIN/" --trusted-host "$RAILWAY_PUBLIC_DOMAIN" >> /app/dsh.log 2>&1
    else
      dsh --profile web --no-open --host 127.0.0.1 --port 3080 >> /app/dsh.log 2>&1
    fi
    echo "dsh exited, restarting in 2s"
    sleep 2
  done
) &
exec node /app/proxy.js
