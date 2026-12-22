FROM minecraft-server-base:latest

COPY --from=certs mitmproxy.crt /usr/local/share/ca-certificates/mitmproxy.crt
RUN apt update && apt -y install --no-install-recommends ca-certificates git && update-ca-certificates 

# -- install RCON client 
WORKDIR ${HOME}/tools 
RUN git clone https://github.com/Tiiffi/mcrcon.git \
  && cd mcrcon \
  && gcc -std=gnu11 -pedantic -Wall -Wextra -O2 -s -o mcrcon mcrcon.c 

ARG HASH
ENV HASH=${HASH}

ARG VERSIONSET 
ENV VERSIONSET=${VERSIONSET}

ARG URL 
ENV URL=${URL}

ARG MODS
ENV MODS=${MODS}

ARG OTEL_VERSION 
ENV OTEL_VERSION=${OTEL_VERSION}

WORKDIR /opt/otel 
RUN curl -O -L https://github.com/open-telemetry/opentelemetry-java-instrumentation/releases/download/${OTEL_VERSION}/opentelemetry-javaagent.jar \
  && chmod 644 opentelemetry-javaagent.jar

# -- download server
WORKDIR ${HOME}/server

COPY pull_server.sh . 

RUN ./pull_server.sh 

WORKDIR ${HOME}

# -- do not use -r, we need 1000
RUN useradd -m -U -d ${HOME} -s /bin/bash minecraft

COPY start.sh .

RUN chown -R minecraft:minecraft . \
  && find . -name "*.sh" -execdir chmod +x '{}' \;

COPY patch ${HOME}/server/patch

COPY whitelist.json ${HOME}/server/whitelist.json

EXPOSE 25565
EXPOSE 25575

USER minecraft 

# VOLUME /opt/minecraft/server/world 

CMD ["./start.sh"]
