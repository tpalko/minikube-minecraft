#!/bin/bash 

set -eou pipefail

# echo "Sourcing scripts/common.sh from ${PWD}/build.sh"
# . scripts/common.sh 

DOCKER_CMD=$(command -v podman || command -v docker)

echo "Building base image"
echo "Args: $@"

OPENJDK_ARCHIVE_URL=https://download.java.net/java/GA/jdk21.0.2/f2283984656d49d69e91c558476027ac/13/GPL/openjdk-21.0.2_linux-x64_bin.tar.gz
JDK_VERSION=21.0.2

if version_gte "$VERSION" "26.2"; then 
    OPENJDK_ARCHIVE_URL=https://download.java.net/java/GA/jdk26.0.1/458fda22e4c54d5ba572ab8d2b22eb83/8/GPL/openjdk-26.0.1_linux-x64_bin.tar.gz
    JDK_VERSION=26.0.1    
fi 

echo "OpenJDK ${JDK_VERSION}"

echo -n "Ok? y/N "
read OK
[[ $OK =~ y|Y ]] || {
    echo "Quitting!"
    exit 0
}

${DOCKER_CMD} build \
    $@ \
    --build-arg OPENJDK_ARCHIVE_URL=${OPENJDK_ARCHIVE_URL} \
    --build-arg JDK_VERSION=${JDK_VERSION} \
    -t minecraft-server-base:latest .
