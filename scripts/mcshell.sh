#!/bin/bash 

LOCATE_PLAYER_GREP="UUID of player|with entity id|moved too quickly|Teleported"

function usage() {
  printf "Usage:\n\n"
  printf "\t$0 ACTION -v VERSION\n\n"
  printf "ACTION:\n\n"
  printf "\tshell - shell into running server container\n"
  printf "\tlogs - tail running server container logs\n"
  printf "\tlocate - find log records pertaining to player location\n\t=> ${LOCATE_PLAYER_GREP}\n\n"
}

case $1 in 
  shell|logs)   ACTION=$1
                shift 
                ;;
  locate)       ACTION=$1                
                shift
                ;;
  *)            usage 
                exit 1
                ;;
esac 

. common 
. .env 

function do_thing() {

  case ${TARGET_PLATFORM} in 
    minikube)   case ${ACTION} in 
                  locate) CMD="kubectl -n minecraft logs -l app=${MATCH} --tail=-1"
                          echo ${CMD}
                          ${CMD} | grep -Ei "${LOCATE_PLAYER_GREP}"
                          ;;
                  shell)  kubectl -n minecraft exec -it $(kubectl -n minecraft get pod -l "app=${MATCH}" -o name | head -n 1) -- /bin/bash 
                          ;;
                  logs)   kubectl -n minecraft logs -l "app=${MATCH}" -f
                          ;;
                esac 
                ;;
    docker)     CONTAINER=$(podman ps --filter="name=${MATCH}" --filter="status=running" -q)
                if [[ -z "${CONTAINER}" ]]; then 
                  echo "No container matching ${MATCH} for ${TARGET_PLATFORM} platform"
                  exit 1
                fi 
                case ${ACTION} in 
                  locate) podman logs -f ${CONTAINER} | grep -Ei "${LOCATE_PLAYER_GREP}"
                          ;;
                  shell)  podman exec -itu 0 ${CONTAINER} /bin/bash 
                          ;;
                  logs)   podman logs -f ${CONTAINER}
                          ;;
                esac 
                ;;
    esac 
}

menu 

if [[ -z "${VERSION}" ]]; then 
  usage 
  exit 1
fi 

TARGET_PLATFORM=$(version_parameter target_platform)
MATCH="${IMAGE}-${VERSION}-${WORLD_NAME}"

echo "TARGET_PLATFORM=${TARGET_PLATFORM}, ACTION=${ACTION}, MATCH=${MATCH}"

do_thing 
