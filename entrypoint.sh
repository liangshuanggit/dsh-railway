#!/bin/sh
set -eu
mkdir -p "$DSH_HOME" /app/workspace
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
