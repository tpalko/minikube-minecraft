#!/bin/bash

set -e 

SPECVERSION=
BUILD_CONTEXT_DEFAULT=minikube 
BUILD_CONTEXT=${BUILD_CONTEXT:=${BUILD_CONTEXT_DEFAULT}}

while [[ $# -gt 0 ]]; do 
  case $1 in 
    -v)     SPECVERSION=$2
            shift; shift 
            ;;
    -c)     BUILD_CONTEXT=$2
            shift; shift
            ;;
      *)    echo "Ignoring $1"
            shift 
            ;;
  esac 
done 

. common
. .env 

for VERSION_WORLD in ${VERSION_ARRAY[@]}; do 

  VERSION=${VERSION_WORLD%%\,*}
  WORLD_NAME=${VERSION_WORLD##*\,}

  if [[ -n "${SPECVERSION}" && "${VERSION}" != "${SPECVERSION}" ]]; then 
    continue 
  fi 

  HASH=$(lookup_version_hash)
  
  echo "Building ${IMAGE}:${VERSION} from ${HASH} for ${BUILD_CONTEXT}"  

  if [[ "${BUILD_CONTEXT}" = "minikube" ]]; then 
    echo "Entering minikube environment (BUILD_CONTEXT=${BUILD_CONTEXT})"
    . ../scripts/minikube-env.sh
  else 
    echo "Not entering minikube environment (BUILD_CONTEXT=${BUILD_CONTEXT})"
  fi 

  pushd ../
  ./build.sh $@
  popd 

  docker build $@ -t ${IMAGE}:${VERSION} --build-arg HASH=${HASH} . 

  if [[ "${BUILD_CONTEXT}" = "minikube" ]]; then 
    . ../scripts/minikube-env-deactivate.sh
  fi 
  
done 


