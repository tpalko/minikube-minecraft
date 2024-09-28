FROM debian:stable-slim

RUN apt -y update \
  && apt -y install \ 
    build-essential \
    ca-certificates-java \
    curl \
    git \
    jq \
    wget \
    gettext-base \
    procps \
    telnet \
    vim \
  && apt clean \
  && update-ca-certificates -f

# https://minecraft.fandom.com/wiki/Server/Requirements
# >= 1.17 requires JRE 16
# >= 1.18 requires JRE 17
# (removed installation of openjdk-17-jdk in favor of 21 here)
RUN wget https://download.java.net/java/GA/jdk21.0.2/f2283984656d49d69e91c558476027ac/13/GPL/openjdk-21.0.2_linux-x64_bin.tar.gz \
  && tar -xvf openjdk-21.0.2_linux-x64_bin.tar.gz \
  && mv jdk-21.0.2/ /usr/local/jdk-21 

ENV JAVA_HOME=/usr/local/jdk-21
ENV JAVA_LINK=/usr/bin/java 

RUN update-alternatives --install ${JAVA_LINK} java ${JAVA_HOME}/bin/java 10 \
  && update-alternatives --set java ${JAVA_HOME}/bin/java 

ENV HOME /opt/minecraft
ENV JAVA_TOOL_OPTIONS=-XX:+UseContainerSupport

WORKDIR ${HOME}

RUN mkdir -p ${HOME}/backups \
  && mkdir -p ${HOME}/tools \
  && mkdir -p ${HOME}/log
  
COPY scripts ./scripts

VOLUME ${HOME}/backups
