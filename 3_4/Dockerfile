FROM docker:29.10.1-cli-alpine3.24
WORKDIR /usr/local/app
RUN apk add --no-cache bash

COPY builder.sh /usr/local/app/.
RUN chmod +x /usr/local/app/builder.sh

ENTRYPOINT ["/usr/local/app/builder.sh"]
