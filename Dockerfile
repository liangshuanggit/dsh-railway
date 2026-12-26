FROM node:24-bookworm-slim
RUN npm install -g @deepseek-ai/dsh@0.3.0-rc.5 pnpm && npm cache clean --force
WORKDIR /app
ENV HOME=/app DSH_HOME=/app/.dsh
RUN mkdir -p /app/.dsh && dsh plugin --profile web add dsh-static-token
COPY entrypoint.sh proxy.js download-tlxm.js /app/
RUN chmod +x /app/entrypoint.sh && node /app/download-tlxm.js && ls -l /app/workspace && cp -a /app/.dsh /app/dsh-seed && cp -a /app/workspace /app/workspace-seed
CMD ["/app/entrypoint.sh"]
