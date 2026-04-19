FROM alpine:latest
RUN apk add --no-cache bash python3 unzip py3-pip docker-cli && pip3 install docker --break-system-package
COPY orchestrator.sh /usr/local/bin/orchestrator.sh
RUN chmod +x /usr/local/bin/orchestrator.sh
WORKDIR /usr/local/bin/
ENTRYPOINT ["/usr/local/bin/orchestrator.sh"]
