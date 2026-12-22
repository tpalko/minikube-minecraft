#!/bin/bash 

# set -e 

DOCKER_CMD=$(which podman || which docker)
PLATFORM=k3s

while [[ $# -gt 0 ]]; do 
  case $1 in 
    start|stop)   ACTION=$1
                  shift 
                  ;;
    -p)           PLATFORM=$2
                  shift; shift 
                  ;;
    *)            echo "Usage: $0 start|stop"
                  exit 1
                  ;;
  esac 
done 

if [[ $PLATFORM = minikube ]]; then 
  MINIKUBE_IP=$(minikube ip)
  MINIKUBE_INTERFACE=br-$($DOCKER_CMD network ls --filter="name=minikube" -q)
fi 

NETWORK=host
NAME=minecraft-proxy
EXISTING_PROXY_CONTAINER=$($DOCKER_CMD ps --filter="name=${NAME}" -q)
DEAD_CONTAINER=$($DOCKER_CMD ps -qa --filter="name=${NAME}")
INTERACTIVE=${INTERACTIVE:=0}

function find_host_for_version() {

  POD_NAME=$(kubectl -n minecraft get pod -o name | grep ${IMAGE}-${VERSION}-${WORLD_NAME})
  NEW_HOST=""

  if [[ -z "${POD_NAME}" ]]; then 
    echo "No pod found matching ${IMAGE}-${VERSION}-${WORLD_NAME}"
    return 2
  fi 
  
  NEW_HOST=$(kubectl -n minecraft get ${POD_NAME} -o json | jq -r ".status.podIP")
  
  #HOST_CONTAINER_FILTER="^k8s_POD_${IMAGE}-${VERSION}-[a-f0-9]{9,10}-[a-z0-9]{5}_"
  #DOCKER_CONTAINER_ID=$($DOCKER_CMD ps --filter="name=${HOST_CONTAINER_FILTER}" -q)

  #if [[ -z "${DOCKER_CONTAINER_ID}" ]]; then 
  #  echo "No running container found for ${HOST_CONTAINER_FILTER}"
  #  #$DOCKER_CMD ps
  #  return 1 
  #else
  #  echo "Running container: ${HOST_CONTAINER_FILTER}"
  #fi 

  #NEW_HOST=$($DOCKER_CMD inspect $($DOCKER_CMD ps --filter="name=${HOST_CONTAINER_FILTER}" -q) | jq -r ".[] | .NetworkSettings | .Networks | .bridge | .IPAddress")
  
  if [[ -z "${NEW_HOST}" || "${NEW_HOST}" = "null" ]]; then 
    echo "No IP address found for ${IMAGE}-${VERSION}-${WORLD_NAME}"
    return 2
  fi 

  VERSION_HOST_ARRAY=(${NEW_HOST})

  if [[ ${#VERSION_HOST_ARRAY[@]} -gt 1 ]]; then 
    echo "Multiple IP addresses found for ${IMAGE}-${VERSION}-${WORLD_NAME}: ${VERSION_HOST_ARRAY[@]}"
    return 2
  fi 

  echo ${NEW_HOST}
}

function scrape_hosts() {

  CONFIG_PATH=$1
  
  # source java 
  pushd ${CONFIG_PATH}

  . common 
  . .env 

  HOSTS_ARRAY=${TYPE}_HOSTS 
  VERSION_HOST_PAIRS_ARRAY=${TYPE}_VERSION_HOST_PAIRS

  echo "${WORLD_ARRAY[@]}"

  for VERSION_N in ${WORLD_ARRAY[@]}; do 

    export VERSION=${VERSION_N%%\,*}
    export WORLD_NAME=${VERSION_N##*\,}

    echo ""
    echo "---"
    echo "Looking for pod: ${TYPE} type, world ${WORLD_NAME}, version ${VERSION}"  
    NEW_HOST=$(find_host_for_version)
    RES=$?

    if [[ ${RES} -eq 0 && -n "${NEW_HOST}" ]]; then 
      echo "Found ${NEW_HOST} for ${VERSION}"
    #elif [[ ${RES} -eq 2 ]]; then 
      #echo "host search resulted in \"${NEW_HOST}\", subbing in minikube as host"
      #NEW_HOST=10.244.0.3
    else
      echo "host search failed: code ${RES}: ${NEW_HOST}"
      continue
    fi 

    if [[ -n "${NEW_HOST}" ]]; then 
      eval "${HOSTS_ARRAY}+=(${NEW_HOST})"
      eval "${VERSION_HOST_PAIRS_ARRAY}+=(${VERSION}=${NEW_HOST})"
      NEW_HOST=
    fi 

  done 

  popd 

}

# source minikube env 
[[ $PLATFORM = minikube ]] && . ../scripts/minikube-env.sh || echo "not sourcing minikube-env (PLATFORM=$PLATFORM)"

scrape_hosts ../java
scrape_hosts ../bedrock

# clear minikube env 
[[ $PLATFORM = minikube ]] && . ../scripts/minikube-env-deactivate.sh || echo "not deactivating minikube-env (PLATFORM=$PLATFORM)"

if [[ ${#java_HOSTS[@]} -eq 0 && ${#bedrock_HOSTS[@]} -eq 0 ]]; then 
  echo "Neither Java nor Bedrock appears to have any hosts."
  exit 0
fi 

echo "Found Java hosts: ${java_HOSTS[@]}"
echo "Found Bedrock hosts: ${bedrock_HOSTS[@]}"

. .env 

function confirm() {
  if [[ "${INTERACTIVE}" != "0" ]]; then 
    echo -n "OK? y/N "
    read OK
    if [[ "${OK}" != "y" ]]; then 
      echo "Quitting.."
      exit 0
    fi 
  fi 
}
 
[[ $PLATFORM = minikube && (-z "${MINIKUBE_IP}" || "${MINIKUBE_INTERFACE}" = "br-") ]] \
  && echo "minikube IP or interface could not be identified. please exit any minikube docker environment" && exit 1

function clear_routes() {
  
  readarray ROUTE_CLEAR_CMD <<< "$(sudo route -ne \
    | grep -E "^172\.17\.0\.[0-9]\s+${MINIKUBE_IP}\s+255\.255\.255\.255\s+UGH\s+0\s+0\s+0\s+${MINIKUBE_INTERFACE}$" \
    | awk  '{ print "sudo route del -net "$1" gw "$2" netmask "$3" dev "$8 }')"

  [[ -z "${ROUTE_CLEAR_CMD}" ]] && echo "No routes to clear" && return 

  echo "Clearing routes:"
  echo "${ROUTE_CLEAR_CMD[@]}"
  confirm 
  for ROUTE_CLEAR_LINE in "${ROUTE_CLEAR_CMD[@]}"; do 
    echo "Running ${ROUTE_CLEAR_LINE}"
    ${ROUTE_CLEAR_LINE}
  done 
}

function add_route() {
  for HOST in ${bedrock_HOSTS[@]} ${java_HOSTS[@]}; do 
    NEW_ROUTE="route add -net ${HOST} gw ${MINIKUBE_IP} netmask 255.255.255.255 dev ${MINIKUBE_INTERFACE}"
    echo "Adding route:"
    echo "${NEW_ROUTE}"
    confirm 
    sudo ${NEW_ROUTE} \
      || (
          [[ $? -eq 127 ]] \
          && echo "mayhaps thou unprivileged?" \
          || echo "mayhaps thy route heretofore be in place?" 
      )
  done 
}

function remove_container() {
  if [[ "${REPLACE}" = "y" ]]; then 
    DOCKER_STOP_CMD="$DOCKER_CMD stop ${NAME}"
    DOCKER_REMOVE_CMD="$DOCKER_CMD rm ${NAME}"
    echo "Removing ${NAME}"
    ${DOCKER_STOP_CMD} && (${DOCKER_REMOVE_CMD} 2>/dev/null || true)
  fi 
}

function build_image() {
  DOCKER_BUILD_CMD="$DOCKER_CMD build --network ${NETWORK} -t minecraft-proxy:latest ."  
  echo "Building new image.."
  ${DOCKER_BUILD_CMD}
}

function run_container() {
  NETWORKPARAM=
  NAMEPARAM=
  [[ -n "${NETWORK}" ]] && NETWORKPARAM="--network ${NETWORK}"
  [[ -n "${NAME}" ]] && NAMEPARAM="--name ${NAME}"
  # -- published ports are discarded when using host network mode
  # -p ${MINECRAFT_PROXY_QUERY_PORT}:${MINECRAFT_PROXY_QUERY_PORT} \
  # -p ${MINECRAFT_PROXY_RCON_PORT}:${MINECRAFT_PROXY_RCON_PORT} \
  if [[ -z "${EXISTING_PROXY_CONTAINER}" && -n "${DEAD_CONTAINER}" ]]; then 
    echo "Removing dead container.."
    $DOCKER_CMD rm ${NAME}
  fi 
  
  JAVA_HOST_STRING="$(echo ${java_VERSION_HOST_PAIRS[@]})"
  BEDROCK_HOST_STRING="$(echo ${bedrock_VERSION_HOST_PAIRS[@]})"

  # JAVA_HOST_STRING="$(echo ${JAVA_HOSTS[@]})"
  DOCKER_RUN_CMD="$DOCKER_CMD run -d --env-file .env \
    -e JAVA_VERSION_HOST_PAIRS=${JAVA_HOST_STRING// /:} \
    -e BEDROCK_VERSION_HOST_PAIRS=${BEDROCK_HOST_STRING// /:} \
    -p 25565:25565 \
    ${NAMEPARAM} ${NETWORKPARAM} minecraft-proxy:latest"
  echo "--------------------------------------------------"
  echo "-- Starting new comtainer.. $(date)"
  echo "${DOCKER_RUN_CMD}"
  echo ""
  ${DOCKER_RUN_CMD}
}

REPLACE=
if [[ -n "${EXISTING_PROXY_CONTAINER}" ]]; then 
  echo "${NAME} is already running. We still stop it."
  confirm 
  REPLACE=y
fi 

remove_container && clear_routes

if [[ "${ACTION}" = "start" ]]; then 
   add_route \
    && build_image \
    && run_container
elif [[ "${ACTION}" = "stop" ]]; then 
  echo "Have a nice day!"
fi 
