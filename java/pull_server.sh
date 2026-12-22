#!/bin/bash 

JAR_OPTS="nogui"

if [[ -n "${HASH}" ]]; then 
    echo "Have hash ${HASH}"
    URL=https://launcher.mojang.com/v1/objects/${HASH}/server.jar
    echo "Pulling server from ${URL}"
    curl -o server.jar ${URL}
    java -jar server.jar ${JAR_OPTS} || echo "eula needs a fixin, that's ok"
elif [[ -n "${VERSIONSET}" ]]; then 
    echo "Have version set ${VERSIONSET}"
    URL=https://maven.minecraftforge.net/net/minecraftforge/forge/${VERSIONSET}/forge-${VERSIONSET}-installer.jar
    # https://maven.minecraftforge.net/net/minecraftforge/forge/${VERSIONSET}/forge-${VERSIONSET}-installer.jar
    # https://maven.minecraftforge.net/net/minecraftforge/forge/1.20.1-47.4.10/forge-1.20.1-47.4.10-installer.jar
    echo "Pulling server from ${URL}"
    curl -o server.jar ${URL}
    java -jar server.jar --installServer
    ./run.sh || echo "eula needs a fixin, that's ok"
elif [[ -n "${URL}" ]]; then 
    echo "Have URL ${URL}"
    curl -o server.jar ${URL}
    java -jar server.jar ${JAR_OPTS} || echo "eula needs a fixin, that's ok"
else 
    echo "One of HASH or VERSIONSET must be set"
    exit 1 
fi 

sed -i "s/eula=false/eula=true/" eula.txt

## -- 26.2
# https://piston-data.mojang.com/v1/objects/823e2250d24b3ddac457a60c92a6a941943fcd6a/server.jar
# -- 1.20.1
# https://piston-data.mojang.com/v1/objects/84194a2f286ef7c14ed7ce0090dba59902951553/server.jar
## -- DEPRECATED: please see java/envmanager + java/.jenv
# -- 1.20
#RUN wget https://piston-data.mojang.com/v1/objects/15c777e2cfe0556eef19aab534b186c0c6f277e1/server.jar
# -- 1.20-pre-release-1
#RUN wget https://piston-data.mojang.com/v1/objects/95ac4bf3d2f4ae57687493f5232d3f58334b85d2/server.jar
# -- 1.19.4
#RUN wget https://piston-data.mojang.com/v1/objects/8f3112a1049751cc472ec13e397eade5336ca7ae/server.jar
# -- 1.19.3
#RUN wget https://launcher.mojang.com/v1/objects/c9df48efed58511cdd0213c56b9013a7b5c9ac1f/server.jar
# -- 1.18.2
#RUN wget https://launcher.mojang.com/v1/objects/c8f83c5655308435b3dcf03c06d9fe8740a77469/server.jar
# -- 1.18.1
#RUN wget https://launcher.mojang.com/v1/objects/125e5adf40c659fd3bce3e66e67a16bb49ecc1b9/server.jar
# -- 1.16.5
#RUN wget https://launcher.mojang.com/v1/objects/1b557e7b033b583cd9f66746b7a9ab1ec1673ced/server.jar
# -- 1.16.3
#RUN wget https://launcher.mojang.com/v1/objects/f02f4473dbf152c23d7d484952121db0b36698cb/server.jar

# RUN mkdir patch \
#   && cd patch \
#   && wget https://launcher.mojang.com/v1/objects/02937d122c86ce73319ef9975b58896fc1b491d1/log4j2_112-116.xml \
#   && chmod 755 log4j2_112-116.xml
