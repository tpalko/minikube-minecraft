#!/bin/bash

set -eou pipefail

DOCKER_CMD=$(command -v podman || command -v docker)
SPECVERSION=
MODS=off
export SERVER_TYPE=mojang
DEFAULT_BUILD_CONTEXT=k3s
BUILD_CONTEXT=

while [[ $# -gt 0 ]]; do
  case $1 in
  -v)
    SPECVERSION=$2
    shift
    shift
    ;;
  -c)
    BUILD_CONTEXT=$2
    shift
    shift
    ;;
  -m)
    MODS=on
    shift
    ;;
  -t)
    SERVER_TYPE=$2
    shift
    shift
    ;;
  *)
    echo "Ignoring $1"
    shift
    ;;
  --)
    shift
    REMAINDER=$@
    break
    ;;
  esac
done

BUILD_CONTEXT=${BUILD_CONTEXT:-${DEFAULT_BUILD_CONTEXT}}

echo "Sourcing common from ${PWD}/build.sh"
. common
. ../charts/minecraft/files/.env

# -- override server type if mods are on
if [[ ${MODS} = on ]]; then
  SERVER_TYPE=forge
fi

for VERSION_WORLD in ${VERSION_ARRAY[@]}; do

  export VERSION=${VERSION_WORLD%%\,*}
  # WORLD_NAME=${VERSION_WORLD##*\,}

  if [[ -n "${SPECVERSION}" && "${VERSION}" != "${SPECVERSION}" ]]; then
    echo "Skipping ${VERSION}.."
    continue
  fi

  HASH=$(lookup_version_hash)
  VERSIONSET=$(lookup_version_versionset)
  URL=$(lookup_version_url)
  OTEL_VERSION=v2.34.0

  echo "lookups: HASH=${HASH}, VERSIONSET=${VERSIONSET}, URL=${URL}"

  HASH=$([[ ${HASH} = "null" ]] && echo "" || echo ${HASH})
  VERSIONSET=$([[ ${VERSIONSET} = "null" ]] && echo "" || echo ${VERSIONSET})
  URL=$([[ ${URL} = "null" ]] && echo "" || echo ${URL})

  echo "resolved: HASH=${HASH}, VERSIONSET=${VERSIONSET}, URL=${URL}"

  [[ -z ${HASH} && -z ${VERSIONSET} && -z ${URL} ]] && echo "Neither HASH nor VERSIONSET nor URL exists for ${VERSION}, _and that's okay_"

  echo "*********************************************************************"
  echo "**"
  echo "**     Building ${IMAGE}:${VERSION} from ${HASH}/${VERSIONSET}/${URL} for ${BUILD_CONTEXT}, mods enabled ${MODS}"
  echo "**"
  echo "*********************************************************************"

  if [[ "${BUILD_CONTEXT}" = "minikube" ]]; then
    echo "Entering minikube environment (BUILD_CONTEXT=${BUILD_CONTEXT})"
    . ../scripts/minikube-env.sh
  else
    echo "Not entering minikube environment (BUILD_CONTEXT=${BUILD_CONTEXT})"
  fi

  pushd ../
  ./build.sh ${REMAINDER:-}
  popd

  BUILD_TAG=${VERSION}
  [[ ${MODS} = on ]] && BUILD_TAG=${BUILD_TAG}m

  BUILD_TAG_DATESTAMP=$(date +%Y.%m.%d)
  BUILD_TAG_SECONDS=$(( ($(date -u +%s) - $(date -u -d "00:00:00-00:00" +%s)) % 86400 ))
  FULL_TAG=${BUILD_TAG}-${BUILD_TAG_DATESTAMP}.${BUILD_TAG_SECONDS}
  BUILD_TARGET=192.168.1.2:5000/${IMAGE}:${FULL_TAG}

  ${DOCKER_CMD} build ${REMAINDER:-} -t ${BUILD_TARGET} \
    --build-context certs=/usr/local/share/ca-certificates \
    --build-arg VERSION=${VERSION} \
    --build-arg OTEL_VERSION=${OTEL_VERSION} \
    --build-arg HASH=${HASH} \
    --build-arg VERSIONSET=${VERSIONSET} \
    --build-arg URL=${URL} \
    --build-arg MODS=${MODS} \
    .

  # -- only if we need to have this image on a registry somewhere
  # -- otherwise, building within minikube-env is sufficient
  # ${DOCKER_CMD} tag ${IMAGE}:${BUILD_TAG} ${IMAGE}:${BUILD_TAG}
  echo "Pushing ${BUILD_TARGET}"
  ${DOCKER_CMD} push ${BUILD_TARGET}

  $COMMON_PY update_version_image_tag $SERVER_TYPE $VERSION ${FULL_TAG}

  if [[ "${BUILD_CONTEXT}" = "minikube" ]]; then
    . ../scripts/minikube-env-deactivate.sh
  fi

done
