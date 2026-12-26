FROM node:24-bookworm-slim
RUN npm install -g @deepseek-ai/dsh@0.3.0-rc.5 && npm cache clean --force
WORKDIR /app
COPY entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh
ENV HOME=/app DSH_HOME=/app/.dsh
CMD ["/app/entrypoint.sh"]
