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

ARG OPENJDK_ARCHIVE_URL 
ARG JDK_VERSION 

# https://minecraft.fandom.com/wiki/Server/Requirements
# >= 1.17 requires JRE 16
# >= 1.18 requires JRE 17
# (removed installation of openjdk-17-jdk in favor of 21 here)
RUN wget ${OPENJDK_ARCHIVE_URL} \
  && tar -xvf ${OPENJDK_ARCHIVE_URL##*/} \
  && mv jdk-${JDK_VERSION}/ /usr/local/jdk-${JDK_VERSION%%.*}

ENV JAVA_HOME=/usr/local/jdk-${JDK_VERSION%%.*}
ENV JAVA_LINK=/usr/bin/java 

RUN update-alternatives --install ${JAVA_LINK} java ${JAVA_HOME}/bin/java 10 \
  && update-alternatives --set java ${JAVA_HOME}/bin/java 

ENV HOME=/opt/minecraft
ENV JAVA_TOOL_OPTIONS=-XX:+UseContainerSupport

WORKDIR ${HOME}

RUN mkdir -p ${HOME}/backups \
  && mkdir -p ${HOME}/tools \
  && mkdir -p ${HOME}/log
  
COPY scripts ./scripts

VOLUME ${HOME}/backups
