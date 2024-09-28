FROM minecraft-server-base:latest

# -- install RCON client 
WORKDIR ${HOME}/tools 
RUN git clone https://github.com/Tiiffi/mcrcon.git \
  && cd mcrcon \
  && gcc -std=gnu11 -pedantic -Wall -Wextra -O2 -s -o mcrcon mcrcon.c 

# -- download server
WORKDIR ${HOME}/server

ARG HASH
ENV HASH=${HASH}

ARG VERSIONSET 
ENV VERSIONSET=${VERSIONSET}

ARG MODS
ENV MODS=${MODS}

COPY pull_server.sh . 

RUN ./pull_server.sh 

WORKDIR ${HOME}

RUN useradd -r -m -U -d ${HOME} -s /bin/bash minecraft

COPY start.sh .

RUN chown -R minecraft:minecraft . \
  && find . -name "*.sh" -execdir chmod +x '{}' \;

COPY patch ${HOME}/server/patch

EXPOSE 25565
EXPOSE 25575

USER minecraft 

# VOLUME /opt/minecraft/server/world 

CMD ["./start.sh"]
