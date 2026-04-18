FROM alpine:latest
RUN apk add --no-cache bash
COPY orchestrator.sh /usr/local/bin/orchestrator.sh
RUN chmod +x /usr/local/bin/sidecar.sh
ENTRYPOINT ["/usr/local/bin/orchestrator.sh"]
