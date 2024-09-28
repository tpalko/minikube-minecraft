#!/bin/bash

set -e 

SPECVERSION=
BUILD_CONTEXT_DEFAULT=minikube 
MODS=off
export SERVER_TYPE 
BUILD_CONTEXT=${BUILD_CONTEXT:=${BUILD_CONTEXT_DEFAULT}}

while [[ $# -gt 0 ]]; do 
  case $1 in 
    -v)     SPECVERSION=$2
            shift; shift 
            ;;
    -c)     BUILD_CONTEXT=$2
            shift; shift
            ;;
    -m)     MODS=on
            shift
            ;;
      *)    echo "Ignoring $1"
            shift 
            ;;
  esac 
done 

. common
. .env 

if [[ ${MODS} = on ]]; then 
  SERVER_TYPE=forge
else
  SERVER_TYPE=mojang
fi 

for VERSION_WORLD in ${VERSION_ARRAY[@]}; do 

  VERSION=${VERSION_WORLD%%\,*}
  # WORLD_NAME=${VERSION_WORLD##*\,}

  if [[ -n "${SPECVERSION}" && "${VERSION}" != "${SPECVERSION}" ]]; then 
    echo "Skipping ${VERSION}.."
    continue 
  fi 

  HASH=$(lookup_version_hash)
  VERSIONSET=$(lookup_version_versionset)
  
  echo "lookups: HASH=${HASH}, VERSIONSET=${VERSIONSET}"

  HASH=$([[ ${HASH} = "null" ]] && echo "" || echo ${HASH})
  VERSIONSET=$([[ ${VERSIONSET} = "null" ]] && echo "" || echo ${VERSIONSET})

  echo "resolved: HASH=${HASH}, VERSIONSET=${VERSIONSET}"
  
  [[ -z ${HASH} && -z ${VERSIONSET} ]] && echo "Neither HASH nor VERSIONSET exists for ${VERSION}, _and that's okay_"

  echo "*********************************************************************"
  echo "**"
  echo "**     Building ${IMAGE}:${VERSION} from ${HASH}/${VERSIONSET} for ${BUILD_CONTEXT}, mods enabled ${MODS}"  
  echo "**"
  echo "*********************************************************************"

  if [[ "${BUILD_CONTEXT}" = "minikube" ]]; then 
    echo "Entering minikube environment (BUILD_CONTEXT=${BUILD_CONTEXT})"
    . ../scripts/minikube-env.sh
  else 
    echo "Not entering minikube environment (BUILD_CONTEXT=${BUILD_CONTEXT})"
  fi 

  pushd ../
  ./build.sh $@
  popd 

  BUILD_TAG=${VERSION}
  [[ ${MODS} = on ]] && BUILD_TAG=${BUILD_TAG}m

  docker build $@ -t ${IMAGE}:${BUILD_TAG} --build-arg VERSION=${VERSION} --build-arg HASH=${HASH} --build-arg VERSIONSET=${VERSIONSET} --build-arg MODS=${MODS} . 

  if [[ "${BUILD_CONTEXT}" = "minikube" ]]; then 
    . ../scripts/minikube-env-deactivate.sh
  fi 
  
done 


