FROM alpine:latest
RUN apk add --no-cache bash docker-cli curl jq dcron
COPY codespace_cleanup.sh /usr/local/bin/codespace_cleanup.sh
RUN chmod +x /usr/local/bin/codespace_cleanup.sh
COPY crontab /tmp/crontab
RUN crontab /tmp/crontab && rm /tmp/crontab
WORKDIR /usr/local/bin/
CMD ["crond", "-f"]