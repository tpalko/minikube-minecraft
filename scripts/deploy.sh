#!/bin/bash

###############################
#
# `deploy` creates and starts or destroys the server
# if provided with -w WORLD_NAME, the server and backup job use that name
# and reasonable attempts are made to resume that world, by name, either from the latest backup if it exists
# or by determining the current world data is that world
#
# due to how world data is volumed into the server container (both for java and bedrock, the environment WORLD_NAME
# sets the actual mount point of world data, and so world data on the volume is technically _unnamed_ until the server
# is deployed), we must include some metadata in the volumed folder to track which world is currently loaded.
# if the provided -w WORLD_NAME matches, we use the data in-place
# otherwise, we attempt to retrieve world data from a backup
# if a backup does not exist, we clear the folder and allow the server to generate a new world
# if no -w WORLD_NAME is provided, whatever world name configured in the server environment along with world data present under that name are used
# given the world name on the volume metadata matches. if the metadata name does not match, or if no world data is present, as in the case where
# -w WORLD_NAME is provided, backups are checked to see if one exists, and failing all these attempts, the environment world name is intercepted
# and changed to a generic timestamp-based name to avoid a possible actual world with (lost/unreachable) backup history from being "reborn"

set -e

export TYPE
export VOLUME_BASE
export WORLD_BASE
export IMAGE

# while read LINE; do
#   IFS== read -ra PARTS < <(echo $LINE)
#   # -- break up by key/value to preserve quoted values with spaces
#   EXPORT=$(echo "export ${PARTS[0]}=${PARTS[1]}")
#   echo "${EXPORT}"
#   eval ${EXPORT}
# done < <(cat .env | grep -vE "^#")

# export SPEC_VERSION
# export SPEC_WORLD_NAME
export SPEC_BACKUP_FILE
export ALLOW_MIGRATION_FROM_OLD_VERSION

FORCE_WORLD_DATA_WRITE=0
LEVELNAME_FILE=levelname.txt
CONTAINER_USER_ID=1000
CONTAINER_GROUP_ID=1000
DEFAULT_TARGET_PLATFORM=k3s
export TARGET_PLATFORM=

export DEPLOY_METHOD=helm
export DRY_RUN=0

###########################################
#
#   parameter collection
#

ACTION=$1
shift

while [[ $# -gt 0 ]]; do
  case $1 in
  # -v)     SPEC_VERSION=$2
  #         shift; shift
  #         ;;
  # -w)     SPEC_WORLD_NAME=$2
  #         shift; shift
  #         ;;
  -d)
    DEPLOY_METHOD=$2
    shift
    shift
    ;;
  -p)
    TARGET_PLATFORM=$2
    shift
    ;;
  -f)
    FORCE_WORLD_DATA_WRITE=1
    shift
    ;;
  -b)
    SPEC_BACKUP_FILE="$2"
    shift
    shift
    ;;
  -m)
    ALLOW_MIGRATION_FROM_OLD_VERSION="$2"
    shift
    shift
    ;;
  --dry-run)
    DRY_RUN=1
    shift 
    ;;
  *)
    echo "$1 is not recognized as a command-line argument" && exit 1
    ;;
  esac
done

echo "Deploy method: ${DEPLOY_METHOD}"
echo "Target platform: ${TARGET_PLATFORM}"

###########################################
#
#   validation
#

# if [[ -n "${SPEC_BACKUP_FILE}" && (-z "${SPEC_WORLD_NAME}" || -z "${SPEC_VERSION}") ]]; then
#   echo "If a backup file is provided, both a world name and version must be specified - the world referenced by the backup file has a name, we're not going to guess what it is or root around the data looking for it."
#   echo "The world name provided here will henceforth be the name associated with the deployment of the backup file,"
#   echo "and so, this should be a distinct name or this world's true name, so subsequent backups of this world do not conflate with backups of another world"
#   echo "CAUTION: if specifying a backup in the middle of a world's history, subsequent backups of it after deployment will create a historical branch"
#   echo "In which case it would make sense to provide an appropriate alternative name, e.g. myworld-alternate-from-<timestamp>"
#   exit 1
# fi

if [[ -n "${SPEC_BACKUP_FILE}" ]]; then
  echo "${SPEC_BACKUP_FILE} you say..?"

  if [[ "${SPEC_BACKUP_FILE}" =~ .*\.tar\.gz && ! -f "${SPEC_BACKUP_FILE}" ]]; then
    echo "${SPEC_BACKUP_FILE} is an archive but doesn't exist"
    exit 1
  #elif [[ ! -d ${SPEC_BACKUP_FILE} ]]; then
  #  echo "${SPEC_BACKUP_FILE} is a folder, but doesn't exist"
  #  exit 1
  fi
fi

# if [[ -n "${SPEC_WORLD_NAME}" && -z "${SPEC_VERSION}" ]]; then
#   echo "World name was provided, so will not deploy for all versions."
#   echo "Please pick one."
#   exit 1
# fi

# if [[ -n "${SPEC_VERSION}" ]]; then
#   echo "Specified version ${SPEC_VERSION}"
# else
#   echo "Performing on all versions"
# fi

function _create_load_folder() {
  local WORK_FOLDER=_tmp_deploy_load_$(date +%Y%m%dT%H%M%S)
  mkdir -p ${WORK_FOLDER} 2>&1 >/dev/null && echo ${WORK_FOLDER}
}

function clear_world_data() {
  echo "Okay, we're destroying ${VERSIONED_WORLD_HOST_PATH}.."
  DESTROY_CMD="rm -rf ${VERSIONED_WORLD_HOST_PATH}/*"
  target_platform_cmd "${DESTROY_CMD}"
  echo "Destroyed!"
}

function clear_session_lock() {
  if [[ -z "${VERSIONED_WORLD_HOST_PATH}" ]]; then
    echo "Cannot remove session lock: VERSIONED_WORLD_HOST_PATH is not set"
    return
  fi
  echo "Removing session.lock ${VERSIONED_WORLD_HOST_PATH}/session.lock"
  target_platform_cmd "rm -vf ${VERSIONED_WORLD_HOST_PATH}/session.lock"
}

function fix_levelname_file() {
  echo "Creating ${PATH_TO_LEVELNAME_FILE}"
  target_platform_cmd "touch ${PATH_TO_LEVELNAME_FILE}"
  echo "Permissioning ${PATH_TO_LEVELNAME_FILE}"
  target_platform_cmd "chmod 664 ${PATH_TO_LEVELNAME_FILE}"
  echo "Writing level name to ${PATH_TO_LEVELNAME_FILE}"
  target_platform_cmd "echo -n ${WORLD_NAME} > ${PATH_TO_LEVELNAME_FILE}"
}

DOCKER_CMD=$(command -v podman || command -v docker)
DOCKER_COMPOSE_CMD=$(command -v podman-compose || command -v docker-compose)

function target_copy() {
  local SRC="$1"
  local DST="$2"
  echo "copying ${SRC} to ${DST}"
  ls "${SRC}"
  case ${TARGET_PLATFORM} in
  minikube)
    ${DOCKER_CMD} cp "${SRC}" minikube:"${DST}"
    ;;
  *)
    cp -anv "${SRC}" "${DST}"
    ;;
  esac
}

function load() {

  local BACKUP_FILE=$1

  echo "Loading into ${TARGET_PLATFORM}.."
  WORLD_FILES_CMD="find ${VERSIONED_WORLD_HOST_PATH} -type f"
  WORLD_FILES=$(target_platform_cmd "${WORLD_FILES_CMD}" | wc -l)

  if [[ ${WORLD_FILES} -gt 0 ]]; then
    echo "There is world data loaded in ${VERSIONED_WORLD_HOST_PATH} already."
    echo -n "Do you want to destroy it permanently? y/N "
    read DESTROY
    if [[ "${DESTROY}" = "y" ]]; then
      clear_world_data
    else
      echo "Leaving existing world data alone.."
      return
    fi
  else
    echo "No world data found in ${VERSIONED_WORLD_HOST_PATH}, we're clear to deploy."
  fi

  WORK_FOLDER=$(_create_load_folder) || return

  # -- the following if we have a backup file tar.gz
  if [[ "${BACKUP_FILE}" =~ tar.gz ]]; then

    # -- look at WORLD_BASE to see the expected path/structure for backups made from it
    # -- will clue in the --strip-components # for unpacking the backup archive we have
    IFS=/
    read -ra BASEPARTS <<<"${WORLD_BASE}"
    IFS=
    STRIP=$((${#BASEPARTS[@]}))
    echo "${STRIP} components stripping for ${WORLD_BASE}"

    echo "Expanding ${BACKUP_FILE} --> ${WORK_FOLDER}"
    tar -xzvf "${BACKUP_FILE}" -C ${WORK_FOLDER} --strip-components ${STRIP}

  else

    echo "Copying ${BACKUP_FILE} as a world folder.."
    cp -anv ${BACKUP_FILE}/* ${WORK_FOLDER}

  fi

  # -- after unpacking, make sure the world folder has the correct levelname file
  # -- if it doesn't match WORLD_NAME, that's weird
  # -- but otherwise, see a matching value or create it if missing
  if [[ -f "${WORK_FOLDER}/${LEVELNAME_FILE}" ]]; then
    LEVELNAME_CONTENTS=$(cat "${WORK_FOLDER}/${LEVELNAME_FILE}")
    if [[ "${LEVELNAME_CONTENTS}" != "${WORLD_NAME}" ]]; then
      echo "*****"
      echo "*"
      echo "*    WHAT!?!? Replacing incorrect (${LEVELNAME_CONTENTS}) ${LEVELNAME_FILE}"
      echo "*"
      echo "*****"
      mv ${WORK_FOLDER}/${LEVELNAME_FILE} ${WORK_FOLDER}/${LEVELNAME_FILE}.bak
      printf "${WORLD_NAME}" >"${WORK_FOLDER}/${LEVELNAME_FILE}"
    else
      echo "${WORLD_NAME} found as ${LEVELNAME_FILE}"
    fi
  else
    echo "Creating ${WORLD_NAME} as ${LEVELNAME_FILE}"
    printf "${WORLD_NAME}" >"${WORK_FOLDER}/${LEVELNAME_FILE}"
  fi

  chown -R ${USER}:${USER} ${WORK_FOLDER}

  echo "Copying ${BACKUP_FILE} --> ${WORK_FOLDER} --> ${TARGET_PLATFORM} : ${VERSIONED_WORLD_HOST_PATH}"
  target_copy "${WORK_FOLDER}" "${VERSIONED_WORLD_HOST_PATH}"

  echo "Moving ${VERSIONED_WORLD_HOST_PATH}/${WORK_FOLDER}/* --> ${VERSIONED_WORLD_HOST_PATH}"

  echo "move world data up to ${VERSIONED_WORLD_HOST_PATH}, out of transmission folder ${WORK_FOLDER}"
  target_platform_cmd "mv -nv ${VERSIONED_WORLD_HOST_PATH}/${WORK_FOLDER}/* ${VERSIONED_WORLD_HOST_PATH}"
  echo "remove now-empty transmission folder ${VERSIONED_WORLD_HOST_PATH}/${WORK_FOLDER}"
  target_platform_cmd "rm -rvf ${VERSIONED_WORLD_HOST_PATH}/${WORK_FOLDER}"

  clear_session_lock

  echo "remove local work folder ${WORK_FOLDER}"
  rm -rf ${WORK_FOLDER}

  if [[ ${TARGET_PLATFORM} = minikube ]]; then
    target_platform_cmd "chown -R ${CONTAINER_USER_ID}:${CONTAINER_GROUP_ID} ${VERSIONED_WORLD_HOST_PATH}"
  fi

  echo "${BACKUP_FILE} is loaded into (${TARGET_PLATFORM}) ${VERSIONED_WORLD_HOST_PATH}"

  # -- this use case was removed when the process was refactored to use version-worldname combination key
  # -- to change a world name, use envmanager separately, prior to deploy
  # ./envmanager update -v ${VERSION} -w "${WORLD_NAME}"
}

function ensure_namespace() {
  kubectl get namespace ${NAMESPACE} || kubectl create namespace ${NAMESPACE}
}

function kubecmd() {
  local CMD=$1
  ensure_namespace
  echo ${CMD}
  eval "kubectl ${CMD} -n ${NAMESPACE}"
}

function kubeapply() {
  # YAML=
  # while read -e yamlline; do
  #   YAML=$(printf "${YAML}\n${yamlline}")
  # done
  YAML="$1"
  echo "Applying ${YAML}"
  ensure_namespace
  echo "${YAML}" | kubectl -n ${NAMESPACE} apply -f -
}

function kubedel() {
  YAML="$1"
  ensure_namespace
  echo "${YAML}" | kubectl -n ${NAMESPACE} delete -f -
}

function up() {
  # make volume folders on host
  # make PV/PVC for volume folders
  # check if world data already exists in world volume folder
  # get world name from levelname file if it exists
  # find/verify backup to restore and load it into the world volume
  # copy mods into mods volume
  # create configmap, or output docker-compose environment to set
  # create deployment + service or docker-compose up
  # create backup cron on host

  #############################
  #
  # volumes
  #

  VOLUMES=(backups log world)
  if [[ ${MODS} = "on" ]]; then
    VOLUMES+=(mods)
  fi

  if [[ $DEPLOY_METHOD = helm ]]; then 

    export HELM_ARGS="${DEPLOYMENT_NAME_BASE} ../charts/minecraft \
      --namespace minecraft \
      --create-namespace \
      --set image.tag=${IMAGE_TAG} \
      --set env.WORLD_NAME=${WORLD_NAME} \
      --set env.VERSION=${VERSION} \
      --set env.GAMEMODE=${GAMEMODE} \
      --set edition.java.ports.default.nodePort=${NODEPORT_SERVER_PORT} \
      --set edition.java.ports.mcrcon.nodePort=${NODEPORT_RCON_PORT}"

    PV_RENDER_CMD="helm template ${HELM_ARGS} \
      --show-only templates/persistentvolume.yaml"
    
    PV_RENDERED=$(eval $PV_RENDER_CMD)
    
    # echo "PV rendered:"
    # echo "${PV_RENDERED}"

    for PV_LOCAL_PATH in $(echo "${PV_RENDERED}" | yq "select(.kind == \"PersistentVolume\") | .spec.local.path"); do 
      PV_LOCAL_PATH=$(eval echo ${PV_LOCAL_PATH})
      echo "Creating $PV_LOCAL_PATH"
      target_platform_cmd "mkdir -p ${PV_LOCAL_PATH}"
      # if [[ ${TARGET_PLATFORM} = minikube ]]; then
      target_platform_cmd "chown -R ${CONTAINER_USER_ID}:${CONTAINER_GROUP_ID} ${PV_LOCAL_PATH}"
      # fi
      if [[ ${PV_LOCAL_PATH} = *"world" ]]; then 
        echo "Capturing ${PV_LOCAL_PATH} as world folder.."
        export VERSIONED_WORLD_HOST_PATH=${PV_LOCAL_PATH}
        export PATH_TO_LEVELNAME_FILE="${PV_LOCAL_PATH}/${LEVELNAME_FILE}"    
      fi 
    done

  else 

    # -- when the minecraft/ folder is shared from the host to the node VM
    # -- we create the volume folders on the host, and then the PV is created explicitly on them   
    for VOLUME in ${VOLUMES[@]}; do  
      echo "Making ${VERSIONED_VOLUME_HOST_BASE}/${VOLUME}"
      target_platform_cmd "mkdir -p ${VERSIONED_VOLUME_HOST_BASE}/${VOLUME}"
      if [[ ${TARGET_PLATFORM} = minikube ]]; then
        target_platform_cmd "chown -R ${CONTAINER_USER_ID}:${CONTAINER_GROUP_ID} ${VERSIONED_VOLUME_HOST_BASE}/${VOLUME}"
      fi
    done

    export VERSIONED_WORLD_HOST_PATH=${VERSIONED_VOLUME_HOST_BASE}/world
    PATH_TO_LEVELNAME_FILE="${VERSIONED_WORLD_HOST_PATH}/${LEVELNAME_FILE}"

  fi 

  # -- if docker, we can use docker cp to copy the backup into the volume folder
  if [[ "${TARGET_PLATFORM}" != "docker" ]]; then

    if [[ $DEPLOY_METHOD != "helm" ]]; then
      
      echo "Creating volumes.."
      export VOLUME_TEMPLATE

      case $TARGET_PLATFORM in
      rke)
        case ${LONGHORN_VOL_TYPE} in
        block)
          VOLUME_TEMPLATE=../templates/longhorn-block-volume.yaml
          ;;
        csi)
          VOLUME_TEMPLATE=../templates/longhorn-csi-pv.yaml
          ;;
        pvc)
          VOLUME_TEMPLATE=../templates/longhorn-pvc.yaml
          ;;
        esac
        ;;
      *)
        VOLUME_TEMPLATE=../templates/volume-and-claim.yaml
        ;;
      esac

      for VOLUME in ${VOLUMES[@]}; do
        export VOLUME_TYPE=${VOLUME}
        export VOLUME_SIZE=5Gi
        YAML=$(cat ${VOLUME_TEMPLATE} | envsubst)
        if [[ ${SHOW_TEMPLATES} -eq 1 ]]; then
          echo "${YAML}"
        fi
        echo "Creating ${VOLUME_SIZE} volume and claim for ${VOLUME_TYPE}"
        kubeapply "${YAML}"
        unset VOLUME_TYPE
        unset VOLUME_SIZE
      done
    fi
  fi  

  WORLD_DATA_PRESENT=$(target_platform_cmd "eval \"[[ -s ${VERSIONED_WORLD_HOST_PATH}/level.dat ]] && echo 'yes' || echo 'no'\"")

  # if [[ "${TARGET_PLATFORM}" = "minikube" ]]; then

  #############################
  #
  #     volumes: minikube
  #

  # -- create the "local path" folders for the PersistentVolume resources
  # for VOLUME in world backups; do
  #   echo "Making ${VERSIONED_VOLUME_BASE}/${VOLUME}"
  #   minikube ssh "mkdir -p ${VERSIONED_VOLUME_BASE}/${VOLUME}"
  #   minikube ssh "chown -R ${CONTAINER_USER_ID}:${CONTAINER_GROUP_ID} ${VERSIONED_VOLUME_BASE}/${VOLUME}"
  # done

  # PATH_TO_LEVELNAME_FILE="minecraft/${TYPE}/volumes-${VERSION}/world/${LEVELNAME_FILE}"

  # WORLD_DATA_PRESENT=$(minikube ssh "[[ \$(find ${VERSIONED_WORLD_HOST_PATH}/level.dat 2>/dev/null) ]] && echo -n \"yes\" || echo -n \"no\"")
  # FOUND_WORLD=$(minikube ssh "cat ${PATH_TO_LEVELNAME_FILE} 2>/dev/null" 2>/dev/null || echo "")

  # elif [[ "${TARGET_PLATFORM}" = "docker" || "${TARGET_PLATFORM}" = "rke" ]]; then

  #############################
  #
  #     volumes: docker
  #

  # for VOLUME in backups log world; do
  #   echo "Making ${VERSIONED_VOLUME_BASE}/${VOLUME}"
  #   mkdir -vp ${VERSIONED_VOLUME_BASE}/${VOLUME}
  # done

  # PATH_TO_LEVELNAME_FILE="${VERSIONED_WORLD_HOST_PATH}/${LEVELNAME_FILE}"

  # WORLD_DATA_PRESENT=$([[ $(find ${VERSIONED_WORLD_HOST_PATH}/level.dat 2>/dev/null) ]] && echo -n "yes" || echo -n "no")
  # FOUND_WORLD=$(cat ${PATH_TO_LEVELNAME_FILE} 2>/dev/null || echo "")

  # fi

  FOUND_WORLD=$(target_platform_cmd "cat ${PATH_TO_LEVELNAME_FILE} 2>/dev/null" 2>/dev/null || echo "")

  # -- 10/13/24 NOTE: the below summary seems a bit outdated and somewhat awkwardly worded
  # -- either specific world data or no data at all needs to be in place
  # -- if we have provided a backup file or folder, it needs to be that
  # -- if we have provided a world name, any existing world needs to match or we need to find a backup for that name
  # -- if world data and found world matches WORLD_NAME, leave it be
  # -- this would be a simple server restart / redeployment
  # -- if no world data or found world doesn't match WORLD_NAME, find a backup for WORLD_NAME
  # -- we can look in ${PWD}/backups/${VERSION}/${WORLD_NAME}
  # -- this would be a minikube restart, or deploying a different world in place of an existing deployment
  # -- if a backup is needed and not found, let it be blank
  # -- this would be deploying a new world name

  echo "User provided:"
  echo "SPEC_BACKUP_FILE => ${SPEC_BACKUP_FILE}"
  echo "WORLD_NAME => ${WORLD_NAME}"
  echo "VERSION => ${VERSION}"
  echo "FORCE_WORLD_DATA_WRITE => ${FORCE_WORLD_DATA_WRITE}"

  echo "Configuration:"
  # -- VOLUME_HOST_BASE + world name + version
  echo "VERSIONED_VOLUME_BASE => ${VERSIONED_VOLUME_BASE}"
  echo "VERSIONED_VOLUME_HOST_BASE => ${VERSIONED_VOLUME_HOST_BASE}"

  echo "VERSIONED_WORLD_PATH => ${VERSIONED_WORLD_PATH}"
  echo "VERSIONED_WORLD_HOST_PATH => ${VERSIONED_WORLD_HOST_PATH}"

  echo "Inspection:"
  echo "FOUND_WORLD (${PATH_TO_LEVELNAME_FILE}) => ${FOUND_WORLD}"
  echo "is WORLD_DATA_PRESENT => ${WORLD_DATA_PRESENT}"

  # in the following scenarios, -b BACKUP_FILE_OR_FOLDER is "given data"
  # if -b is omitted, this logic is leaving existing data be
  # or if none found, making a best effort to find a backup by version/name
  # in cases where data is found in the volume, we can check the levelname file and complain if it doesn't match what's expected, or not
  WORLD_DATA_FAIL=0
  BACKUP_TO_LOAD=

  if [[ $FORCE_WORLD_DATA_WRITE -eq 1 ]]; then
    echo "You asked to force world data write. Unfortunately this feature has been unimplemented for now."
  fi

  if [[ $WORLD_DATA_PRESENT = yes ]]; then
    if [[ -n "${SPEC_BACKUP_FILE}" ]]; then
      echo "World data is present, but data has also been given by the user."
      echo "We're so confused. Can you help?"
      WORLD_DATA_FAIL=1
    fi

    if [[ -n $FOUND_WORLD && $FOUND_WORLD != $WORLD_NAME ]]; then
      echo "World data is present, but the world name in the levelname file ($FOUND_WORLD) doesn't match the world that's been requested ($WORLD_NAME)."
      echo "You should take a good look before messing with this."
      WORLD_DATA_FAIL=1
    fi
  fi

  if [[ $WORLD_DATA_PRESENT = no ]]; then
    if [[ -n "${SPEC_BACKUP_FILE}" ]]; then
      # - we have no data in the volume and we're given data
      # - deploy the data we're given
      if [[ (-f ${SPEC_BACKUP_FILE} || -d ${SPEC_BACKUP_FILE}) ]]; then
        echo "Using specified backup ${SPEC_BACKUP_FILE}"
        BACKUP_TO_LOAD="${SPEC_BACKUP_FILE}"
      else
        echo "${SPEC_BACKUP_FILE} not found"
        WORLD_DATA_FAIL=1
      fi
    else
      # - we have no data in the volume and we're not given data
      # - look for a backup by version/name
      # - look for a backup by a migrating-from-version/name
      # - if no backup, allow the server to generate a new world
      BACKUP_TO_LOAD=$(find "${PWD}/backups/${VERSION}/${WORLD_NAME}" -name "*.tar.gz" -type f 2>/dev/null | sort -n -r | head -n 1)
      if [[ -z "${BACKUP_TO_LOAD}" && -n "${ALLOW_MIGRATION_FROM_OLD_VERSION}" ]]; then
        echo "No backup found in backups folder, but the user has suggested migrating from version ${ALLOW_MIGRATION_FROM_OLD_VERSION}"
        echo "Searching for a recent backup of ${WORLD_NAME} in backups/${ALLOW_MIGRATION_FROM_OLD_VERSION}/${WORLD_NAME}"
        BACKUP_TO_LOAD=$(find "${PWD}/backups/${ALLOW_MIGRATION_FROM_OLD_VERSION}/${WORLD_NAME}" -name "*.tar.gz" -type f 2>/dev/null | sort -n -r | head -n 1)
      fi
    fi

    if [[ -n "${BACKUP_TO_LOAD}" ]]; then
      echo "Loading backup ${BACKUP_TO_LOAD}"
      load "${BACKUP_TO_LOAD}"
    fi
  fi

  if [[ $WORLD_DATA_FAIL -eq 1 ]]; then
    echo "Could not load world data as expected."
    exit 1
  else
    echo "Allowing server to generate a new world."
  fi

  clear_session_lock

  #############################3
  #
  # mods
  #

  if [[ ${MODS} = "on" ]]; then
    echo "mods are on, removing and recopying.."
    # copy mods out of mods/version/mods-installed to mods folder
    echo "removing ${VERSIONED_VOLUME_HOST_BASE}/mods/*"
    target_platform_cmd "rm -rvf ${VERSIONED_VOLUME_HOST_BASE}/mods/*"

    echo "copying from ${PWD} mods/${VERSION}/mods-installed/ to ${VERSIONED_VOLUME_HOST_BASE}/mods"
    for FILE in mods/${VERSION}/mods-installed/*; do
      target_copy "${FILE}" "${VERSIONED_VOLUME_HOST_BASE}/mods"
    done
    # target_platform_cmd "mv ${VERSIONED_VOLUME_HOST_BASE}/mods/mods-installed/* ${VERSIONED_VOLUME_HOST_BASE}/mods"
    # target_platform_cmd "rm -rvf ${VERSIONED_VOLUME_HOST_BASE}/mods/mods-installed/"
  fi

  #############################3
  #
  # environment
  #

  PATCH_ENVIRONMENT=(VERSION WORLD_NAME GAMEMODE MOTD RCON_PORT SERVER_PORT)

  if [[ "${TARGET_PLATFORM}" = "docker" ]]; then

    echo "IMPORTANT!: Modify docker-compose.yml to include the following as $(environment):"
    for PATCH_ENV in ${PATCH_ENVIRONMENT[@]}; do
      echo "    - ${PATCH_ENV}=\${${PATCH_ENV}}"
    done

  elif [[ $DEPLOY_METHOD != "helm" ]]; then

    echo "Deleting and re-creating ${DEPLOYMENT_NAME_BASE} configmap from .env.."
    (kubecmd "get configmap ${DEPLOYMENT_NAME_BASE}" >/dev/null 2>&1 && kubecmd "delete configmap ${DEPLOYMENT_NAME_BASE}" || true) &&
      kubecmd "create configmap --from-env-file=../charts/minecraft/files/.env ${DEPLOYMENT_NAME_BASE}"

    if [[ "${VERSION}" = "1.16.5" ]]; then
      kubecmd "patch configmap ${DEPLOYMENT_NAME_BASE} --patch '{\"data\": {\"JAVA_CONF\": \"-Dlog4j2.configurationFile=patch/log4j2112116.xml\"}}'"
    fi

    for PATCH_ENV in ${PATCH_ENVIRONMENT[@]}; do
      kubecmd "patch configmap ${DEPLOYMENT_NAME_BASE} --patch '{\"data\": {\"${PATCH_ENV}\": \"${!PATCH_ENV}\"}}'"
    done

    # kubectl patch configmap ${DEPLOYMENT_NAME_BASE} --patch "{\"data\": {\"VERSION\": \"${VERSION}\"}}"
    # kubectl patch configmap ${DEPLOYMENT_NAME_BASE} --patch "{\"data\": {\"WORLD_NAME\": \"${WORLD_NAME}\"}}"
    # kubectl patch configmap ${DEPLOYMENT_NAME_BASE} --patch "{\"data\": {\"GAMEMODE\": \"${GAMEMODE}\"}}"
    # kubectl patch configmap ${DEPLOYMENT_NAME_BASE} --patch "{\"data\": {\"MOTD\": \"${MOTD}\"}}"

  fi

  #############################3
  #
  # deployment
  #

  if [[ "${TARGET_PLATFORM}" = "docker" ]]; then

    ${DOCKER_COMPOSE_CMD} up --force-recreate -d $@

  else

    export IMAGE_PULL_POLICY

    # -- our build.sh will build images into the minikube context (minikube docker-env)
    # -- though any cluster can have images loaded into it
    case ${TARGET_PLATFORM} in
      minikube)
        IMAGE_PULL_POLICY=Never
        ;;
      *)
        IMAGE_PULL_POLICY=Always
        ;;
    esac

    echo "Creating ${DEPLOYMENT_NAME_BASE} deployment, and services.."
    YAML=$(cat ${MINECRAFT_TEMPLATE} | envsubst)
    if [[ ${SHOW_TEMPLATES} -eq 1 ]]; then
      echo "${YAML}"
    fi

    if [[ $DEPLOY_METHOD = "helm" ]]; then

      helm template ${HELM_ARGS} --debug

      helm upgrade --install ${HELM_ARGS}

    else

      kubeapply "${YAML}"
      kubecmd "rollout restart deployment ${DEPLOYMENT_NAME_BASE}"

    fi

    if [[ $TARGET_PLATFORM = minikube ]]; then

      # -- change dots to hyphens for k8s standard domain naming, apparently only a problem for Service
      SERVICE_NAME="${IMAGE}-service-${VERSION_HYPHEN}-${WORLD_NAME}"

      DEPLOY_SERVICES=$(minikube service list | grep ${SERVICE_NAME} -A 1 | grep -v mcrcon)

      export MINIKUBE_URL_CODE
      DEPLOY_MINIKUBE_URL=$(
        [[ ${DEPLOY_SERVICES} =~ [0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}:([0-9]{5}) ]] &&
          echo ${BASH_REMATCH[0]} &&
          MINIKUBE_URL_CODE=$? ||
          (MINIKUBE_URL_CODE=$? && echo "")
      )

      echo "/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/"
      echo "**"
      echo "**"
      echo "** -=-=-=-=-     ${TYPE} ${VERSION} Minikube container URL    -=-=-=-=-=-"
      echo "**"
      if [[ ${MINIKUBE_URL_CODE} -eq 0 ]]; then
        echo "**          ----->    http://${DEPLOY_MINIKUBE_URL}   <-----"
      else
        echo "**                 (URL match statement failed, sorry!)"
      fi
      echo "**"
      echo "**"
      echo "/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/"
    fi

  fi

  #############################3
  #
  # pull and prune backups
  #

  [[ ! -d ${PWD}/backups/${VERSION}/${WORLD_NAME} ]] && mkdir -pv ${PWD}/backups/${VERSION}/${WORLD_NAME}

  add_crontab_backup || return $?
}

function down() {

  #############################3
  #
  # deployment cleanup
  #

  if [[ "${TARGET_PLATFORM}" = "docker" ]]; then

    ${DOCKER_COMPOSE_CMD} down

  else

    if [[ ${DEPLOY_METHOD} = helm ]]; then 
      helm uninstall ${DEPLOYMENT_NAME_BASE} --namespace minecraft
    else 
      echo "Deleting configmap.."
      kubecmd "delete configmap ${DEPLOYMENT_NAME_BASE}" || echo "Env delete failed"
      # cat templates/minecraft_env.yaml | envsubst | kubectl delete -f - || echo "Env delete failed"
      echo "Deleting deployment and services.."
      kubedel "$(cat ${MINECRAFT_TEMPLATE} | envsubst)" || echo "Deployment delete failed"
    fi 
  fi

  #############################3
  #
  # backup cron cleanup
  #

  add_crontab_backup clear

  echo "WARNING - COMMENTED due to this command copies the whole damn folder from the volume / Copying the last of the backups:"
  echo "${BACKUP_CP_CMD} --> ${PWD}/backups/${VERSION}"

  # ${BACKUP_CP_CMD} ${PWD}/backups/${VERSION}/ || echo "Last backup copy failed"
  # docker cp "minikube:${VERSIONED_VOLUME_BASE}/backups/${WORLD_NAME}" "${PWD}/backups/${VERSION}/" || echo "Last backup copy failed"
}

function list() {

  ${DOCKER_COMPOSE_CMD} ps
}

. common
. ../charts/minecraft/files/.env

menu

# -- 11/6/23:
# -- whatever SPEC parameters are passed are used to match on the available worlds
# -- deploy no longer makes changes/updates to .jenv
# -- the worlds that match are acted on
# for VERSION in ${WORLD_ARRAY[@]}; do

#   export VERSION=${VERSION_WORLD%%\,*}
#   export WORLD_NAME=${VERSION_WORLD##*\,}

# if [[ (-n "${SPEC_VERSION}" && "${VERSION}" != "${SPEC_VERSION}") \
#   || (-n "${SPEC_WORLD_NAME}" && "${WORLD_NAME}" != "${SPEC_WORLD_NAME}") ]]; then

#   continue
# fi

export DEPLOYMENT_NAME_BASE=${IMAGE}-${VERSION}-${WORLD_NAME}

export GAMEMODE=$(version_parameter gamemode)
export PORT_OFFSET=$(version_parameter port_offset)
export IMAGE_TAG=$(lookup_version_image_tag)

BASE_JAVA_GAME_PORT=25565
BASE_JAVA_RCON_PORT=25575
# -- setting this at 30565 provides headspace of 2203 simultaneous servers (32767 - 30565 + 1 inclusive)
BASE_JAVA_GAME_NODEPORT_PORT=30565
BASE_JAVA_RCON_NODEPORT_PORT=31075
BASE_BEDROCK_PORT=19132
BASE_BEDROCK_NODEPORT_PORT=31532
BASE_BEDROCK_NODEPORT_UDP_PORT=32032

export SERVER_PORT=${BASE_JAVA_GAME_PORT}
export RCON_PORT=${BASE_JAVA_RCON_PORT}

# valid nodeport range: 30000–32767
export NODEPORT_SERVER_PORT=$((${BASE_JAVA_GAME_NODEPORT_PORT} + ${PORT_OFFSET}))
export NODEPORT_RCON_PORT=$((${BASE_JAVA_RCON_NODEPORT_PORT} + ${PORT_OFFSET}))

if [[ $TYPE = bedrock ]]; then
  export SERVER_PORT=${BASE_BEDROCK_PORT}
  export NODEPORT_SERVER_PORT=$((${BASE_BEDROCK_NODEPORT_PORT} + ${PORT_OFFSET}))
  export NODEPORT_UDP_SERVER_PORT=$((${BASE_BEDROCK_NODEPORT_UDP_PORT} + ${PORT_OFFSET}))
  unset NODEPORT_RCON_PORT
fi

TARGET_PLATFORM=${TARGET_PLATFORM:-$(version_parameter target_platform)}
TARGET_PLATFORM=${TARGET_PLATFORM:-${DEFAULT_TARGET_PLATFORM}}
export MODS=$(version_parameter mods)

export CRONTAB_TITLE="${DEPLOYMENT_NAME_BASE} ${TARGET_PLATFORM} world volume backup"
# -- pulling from .versions based on VERSION now
# export IMAGE_TAG=${VERSION}-2026.12.13.101192
export MINECRAFT_TEMPLATE=templates/minecraft.yaml

# export WORLD_NAME=$(cat .jenv | jq -r ".worlds | .[] | select(.version == \"${VERSION}\") | .world_name")
# export GAMEMODE=$(cat .jenv | jq -r ".worlds | .[] | select(.version == \"${VERSION}\") | .gamemode")
# export TARGET_PLATFORM=$(cat .jenv | jq -r ".worlds | .[] | select(.version == \"${VERSION}\") | .target_platform")

export ORIGINAL_WORLD_NAME=${WORLD_NAME}
export VERSION_HYPHEN=${VERSION//./-}

# if [[ -n "${SPEC_WORLD_NAME}" && "${SPEC_WORLD_NAME}" != "${WORLD_NAME}" ]]; then
#   echo "Provided world name \"${SPEC_WORLD_NAME}\" is different than world name in config \"${WORLD_NAME}\""
#   echo "Config will be updated to ${SPEC_WORLD_NAME} when the world data is put in place"
#   WORLD_NAME="${SPEC_WORLD_NAME}"
# fi

# if [[ -z "${WORLD_NAME}" ]]; then
#   echo "WORLD_NAME cannot be empty, but it is"
#   echo "Check .jenv"
#   exit 1
# fi

echo "Using world name: ${WORLD_NAME}"

export MOTD="${WORLD_NAME}-${VERSION}"
# block, csi, pvc
export LONGHORN_VOL_TYPE=csi

if [[ ${MODS} = on ]]; then
  MOTD=${MOTD}-mods
  # -- is this 'm' embedded in IMAGE_TAG from .versions already?
  # IMAGE_TAG=${IMAGE_TAG}m
  if [[ ${LONGHORN_VOL_TYPE} = "block" ]]; then
    MINECRAFT_TEMPLATE=templates/minecraft-longhorn-block-mods.yaml
  else
    MINECRAFT_TEMPLATE=templates/minecraft-mods.yaml
  fi
fi

# -- volume base
VOLUME_BASE_ENV=VOLUME_BASE_${TARGET_PLATFORM^^}
VOLUME_BASE=${!VOLUME_BASE_ENV}
export VERSIONED_VOLUME_BASE=${VOLUME_BASE}-${WORLD_NAME}-${VERSION}

VOLUME_HOST_BASE_ENV=VOLUME_HOST_BASE_${TARGET_PLATFORM^^}
VOLUME_HOST_BASE=${!VOLUME_HOST_BASE_ENV}
export VERSIONED_VOLUME_HOST_BASE=${VOLUME_HOST_BASE}-${WORLD_NAME}-${VERSION}

export BACKUP_CP_CMD

BACKUP_SRC_FOLDER="${VERSIONED_VOLUME_HOST_BASE}/backups/${WORLD_NAME}"

case ${TARGET_PLATFORM} in
minikube)
  BACKUP_CP_CMD="docker cp minikube:${BACKUP_SRC_FOLDER}"
  ;;
*)
  BACKUP_CP_CMD="cp -anv \"${BACKUP_SRC_FOLDER}\""
  ;;
esac

if [[ "${ACTION}" = "up" ]]; then
  up
elif [[ "${ACTION}" = "down" ]]; then
  down || (echo "Deploy teardown failed ${ERRORMSG}")
fi

# done
