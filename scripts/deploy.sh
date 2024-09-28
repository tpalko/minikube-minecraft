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

export SPEC_VERSION
export SPEC_WORLD_NAME
export SPEC_BACKUP_FILE 
export ALLOW_MIGRATION_FROM_OLD_VERSION

FORCE_WORLD_DATA_WRITE=0
LEVELNAME_FILE=levelname.txt
CONTAINER_USER_ID=999
CONTAINER_GROUP_ID=999

###########################################
#
#   parameter collection 
#

ACTION=$1 
shift 

while [[ $# -gt 0 ]]; do 
  case $1 in 
    -v)     SPEC_VERSION=$2
            shift; shift 
            ;;
    -w)     SPEC_WORLD_NAME=$2
            shift; shift
            ;;
    -f)     FORCE_WORLD_DATA_WRITE=1
            shift
            ;;
    -b)     SPEC_BACKUP_FILE="$2"
            shift; shift 
            ;;
    -m)     ALLOW_MIGRATION_FROM_OLD_VERSION="$2"
            shift; shift 
            ;;
    *)      echo "$1 is not recognized as a command-line argument" && exit 1
            ;;
  esac 
done 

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

if [[ -n "${SPEC_VERSION}" ]]; then 
  echo "Specified version ${SPEC_VERSION}"
else 
  echo "Performing on all versions"
fi 

function _create_load_folder() {
  local WORK_FOLDER=_tmp_deploy_load_$(date +%Y%m%dT%H%M%S)
  mkdir -p ${WORK_FOLDER} 2>&1 > /dev/null && echo ${WORK_FOLDER}
}

function clear_world_data() {
  echo "Okay, we're destroying ${VERSIONED_WORLD_PATH}.."
  DESTROY_CMD="sudo rm -rf ${VERSIONED_WORLD_PATH}/*"
  target_platform_cmd "${DESTROY_CMD}"
  echo "Destroyed!"
}

function clear_session_lock() {
  if [[ -z "${VERSIONED_WORLD_PATH}" ]]; then 
    echo "Cannot remove session lock: VERSIONED_WORLD_PATH is not set"
    return
  fi 
  echo "Removing session.lock ${VERSIONED_WORLD_PATH}/session.lock"
  target_platform_cmd "sudo rm -vf ${VERSIONED_WORLD_PATH}/session.lock"
}

function fix_levelname_file() {
  echo "World data found, but no ${LEVELNAME_FILE} level name file was found. This should be corrected - but has it changed?"
  echo "If it hasn't changed (-w had no effect on the value found in .jenv), we can make a reasonable assumption that this"
  echo "value is what it was when this current world data was placed or generated."
  echo "If it has changed (-w made the value in .jenv something different), we can make a reasonable assumption that the original"
  echo "value is what it was when this current world data was placed or generated."
  if [[ "${ORIGINAL_WORLD_NAME}" = "${WORLD_NAME}" ]]; then 
    echo "No, it hasn't. Guessing \"${WORLD_NAME}\" and writing to ${PATH_TO_LEVELNAME_FILE}"      
    WORLD_NAME_TO_WRITE="${WORLD_NAME}"
  else 
    echo "Yes, it has! Guessing the original value ${ORIGINAL_WORLD_NAME} and writing to ${PATH_TO_LEVELNAME_FILE}"
    WORLD_NAME_TO_WRITE="${ORIGINAL_WORLD_NAME}"      
  fi 

  echo "Creating ${PATH_TO_LEVELNAME_FILE}"
  target_platform_cmd "sudo touch ${PATH_TO_LEVELNAME_FILE}"
  echo "Permissioning ${PATH_TO_LEVELNAME_FILE}"
  target_platform_cmd "sudo chmod 664 ${PATH_TO_LEVELNAME_FILE}"
  #echo "Owning ${PATH_TO_LEVELNAME_FILE}"
  #target_platform_cmd "sudo chown ${CONTAINER_USER_ID}:${CONTAINER_GROUP_ID} ${PATH_TO_LEVELNAME_FILE}"
  echo "Writing level name to ${PATH_TO_LEVELNAME_FILE}"
  target_platform_cmd "echo -n ${WORLD_NAME_TO_WRITE} > ${PATH_TO_LEVELNAME_FILE}"
}

function load() {

  local BACKUP_FILE=$1

  echo "Loading into minikube.."
  WORLD_FILES_CMD="find ${VERSIONED_WORLD_PATH} -type f"
  WORLD_FILES=$(target_platform_cmd "${WORLD_FILES_CMD}" | wc -l)

  if [[ ${WORLD_FILES} -gt 0 ]]; then 
    echo "There is world data loaded in ${VERSIONED_WORLD_PATH} already."
    echo -n "Do you want to destroy it permanently? y/N "
    read DESTROY
    if [[ "${DESTROY}" = "y" ]]; then
      clear_world_data
    else 
      echo "Leaving existing world data alone.."
      return 
    fi 
  else 
    echo "No world data found in ${VERSIONED_WORLD_PATH}, we're clear to deploy."
  fi 
  
  WORK_FOLDER=$(_create_load_folder) || return 

  # -- the following if we have a backup file tar.gz 
  if [[ "${BACKUP_FILE}" =~ tar.gz ]]; then 
    
    # -- look at WORLD_BASE to see the expected path/structure for backups made from it
    # -- will clue in the --strip-components # for unpacking the backup archive we have 
    IFS=/; read -ra BASEPARTS <<< "${WORLD_BASE}"; IFS=;
    STRIP=$(( ${#BASEPARTS[@]} ))
    echo "${STRIP} components stripping for ${WORLD_BASE}"  
  
    echo "Expanding ${BACKUP_FILE} --> ${WORK_FOLDER}"
    sudo tar -xzvf "${BACKUP_FILE}" -C ${WORK_FOLDER} --strip-components ${STRIP}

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
      printf "${WORLD_NAME}" > "${WORK_FOLDER}/${LEVELNAME_FILE}"
    else 
      echo "${WORLD_NAME} found as ${LEVELNAME_FILE}"
    fi     
  else 
    echo "Creating ${WORLD_NAME} as ${LEVELNAME_FILE}"
    printf "${WORLD_NAME}" > "${WORK_FOLDER}/${LEVELNAME_FILE}"
  fi 
  
  sudo chown -R ${USER}:${USER} ${WORK_FOLDER}
  
  echo "Copying ${BACKUP_FILE} --> ${WORK_FOLDER} --> minikube:${VERSIONED_WORLD_PATH}"
  docker cp "${WORK_FOLDER}" minikube:"${VERSIONED_WORLD_PATH}"

  echo "Moving ${VERSIONED_WORLD_PATH}/${WORK_FOLDER}/* --> ${VERSIONED_WORLD_PATH}"
  
  echo "move world data up to ${VERSIONED_WORLD_PATH}, out of transmission folder ${WORK_FOLDER}"
  target_platform_cmd "sudo mv -nv ${VERSIONED_WORLD_PATH}/${WORK_FOLDER}/* ${VERSIONED_WORLD_PATH}"
  echo "remove now-empty transmission folder ${VERSIONED_WORLD_PATH}/${WORK_FOLDER}"
  target_platform_cmd "sudo rm -rvf ${VERSIONED_WORLD_PATH}/${WORK_FOLDER}"
  
  clear_session_lock

  echo "remove local work folder ${WORK_FOLDER}"
  rm -rf ${WORK_FOLDER}
  
  target_platform_cmd "sudo chown -R ${CONTAINER_USER_ID}:${CONTAINER_GROUP_ID} ${VERSIONED_WORLD_PATH}"
  echo "${BACKUP_FILE} is loaded into (${TARGET_PLATFORM}) ${VERSIONED_WORLD_PATH}"

  # -- this use case was removed when the process was refactored to use version-worldname combination key
  # -- to change a world name, use envmanager separately, prior to deploy
  # ./envmanager update -v ${VERSION} -w "${WORLD_NAME}"
}

function get_crontab_cmd() {
  [[ -z "${VERSION}" || -z "${WORLD_NAME}" || -z "${BACKUP_CP_CMD}" || ! -f ${PWD}/cron ]] \
    && echo "Crontab command cannot be generated (VERSION=${VERSION} WORLD_NAME=${WORLD_NAME} BACKUP_CP_CMD=${BACKUP_CP_CMD} or ${PWD}/cron DNE)" \
    && return 1
  echo "VERSION=${VERSION} WORLD_NAME=\"${WORLD_NAME}\" BACKUP_CP_CMD=\"${BACKUP_CP_CMD}\" CRONTAB_TITLE=\"${CRONTAB_TITLE}\" REMOVE_SELF=\"${CLEAR_CRONTAB}\" ${PWD}/cron"
}

function add_crontab_backup() {

  echo "Adding crontab: ${CRONTAB_TITLE}"
  CRONTAB_CMD=$(get_crontab_cmd) || return $?

  printf "$(crontab -l) \n\
# ${CRONTAB_TITLE} \n\
*/15 * * * * ${CRONTAB_CMD} \n\
" | crontab -
}

# function add_crontab_minikube_backup() {

#   # -- docker cp must copy the whole folder, wildcards no happy  
#   # -- notice the docker target does the same thing for parity
#   printf "$(crontab -l) \n\
# # ${CRONTAB_TITLE} \n\
# #*/15 * * * * docker cp \"minikube:${VERSIONED_VOLUME_BASE}/backups/${WORLD_NAME}\" \"${PWD}/backups/${VERSION}/\" \n\
# " | crontab -

# }

# function add_crontab_docker_backup() {

#   printf "$(crontab -l) \n\
# # ${CRONTAB_TITLE} \n\
# */15 * * * * cp -anv \"${VERSIONED_VOLUME_BASE}/backups/${WORLD_NAME}\" \"${PWD}/backups/${VERSION}/\" \n\
# " | crontab -

# }

function up() {

  #############################
  #
  # volumes 
  # 
  VOLUMES=(backups log world)
  if [[ ${MODS} = "on" ]]; then 
    VOLUMES+=(mods)
  fi 

  # -- create the "local path" folders for the PersistentVolume resources
  for VOLUME in ${VOLUMES[@]}; do 
    echo "Making ${VERSIONED_VOLUME_BASE}/${VOLUME}"
    target_platform_cmd "mkdir -p ${VERSIONED_VOLUME_BASE}/${VOLUME}"
    target_platform_cmd "sudo chown -R ${CONTAINER_USER_ID}:${CONTAINER_GROUP_ID} ${VERSIONED_VOLUME_BASE}/${VOLUME}"
  done 

  export VERSIONED_WORLD_PATH=${VERSIONED_VOLUME_BASE}/world  
  PATH_TO_LEVELNAME_FILE="${VERSIONED_WORLD_PATH}/${LEVELNAME_FILE}"
  

  if [[ "${TARGET_PLATFORM}" = "minikube" ]]; then 

    #############################
    #
    #     volumes: minikube
    # 
      
    # -- create the "local path" folders for the PersistentVolume resources
    # for VOLUME in world backups; do 
    #   echo "Making ${VERSIONED_VOLUME_BASE}/${VOLUME}"
    #   minikube ssh "mkdir -p ${VERSIONED_VOLUME_BASE}/${VOLUME}"
    #   minikube ssh "sudo chown -R ${CONTAINER_USER_ID}:${CONTAINER_GROUP_ID} ${VERSIONED_VOLUME_BASE}/${VOLUME}"
    # done 

    
    echo "Creating volumes.."
    for VOLUME in ${VOLUMES[@]}; do 
      export VOLUME_TYPE=${VOLUME}
      export VOLUME_SIZE=10Gi
      YAML=$(cat ../templates/volume-and-claim.yaml | envsubst)      
      if [[ ${SHOW_TEMPLATES} -eq 1 ]]; then 
        echo "${YAML}"
      fi 
      echo "Creating ${VOLUME_SIZE} volume and claim for ${VOLUME_TYPE}"   
      echo "${YAML}" | kubectl apply -f -      
      unset VOLUME_TYPE
      unset VOLUME_SIZE 
    done 

    # PATH_TO_LEVELNAME_FILE="minecraft/${TYPE}/volumes-${VERSION}/world/${LEVELNAME_FILE}"

    WORLD_DATA_PRESENT=$(minikube ssh "[[ \$(find ${VERSIONED_WORLD_PATH}/level.dat 2>/dev/null) ]] && echo -n \"yes\" || echo -n \"no\"")
    # FOUND_WORLD=$(minikube ssh "cat ${PATH_TO_LEVELNAME_FILE} 2>/dev/null" 2>/dev/null || echo "")
    
  elif [[ "${TARGET_PLATFORM}" = "docker" ]]; then 

    #############################
    #
    #     volumes: docker
    # 
    
    # for VOLUME in backups log world; do 
    #   echo "Making ${VERSIONED_VOLUME_BASE}/${VOLUME}"
    #   mkdir -vp ${VERSIONED_VOLUME_BASE}/${VOLUME}
    # done 

    # PATH_TO_LEVELNAME_FILE="${VERSIONED_WORLD_PATH}/${LEVELNAME_FILE}"

    WORLD_DATA_PRESENT=$([[ $(find ${VERSIONED_WORLD_PATH}/level.dat 2>/dev/null) ]] && echo -n "yes" || echo -n "no")
    # FOUND_WORLD=$(cat ${PATH_TO_LEVELNAME_FILE} 2>/dev/null || echo "")

  fi 

  FOUND_WORLD=$(target_platform_cmd "cat ${PATH_TO_LEVELNAME_FILE} 2>/dev/null" 2>/dev/null || echo "")

  # -- either specific world data or no data at all needs to be in place
  # -- if we have provided a backup file or folder, it needs to be that
  # -- if we have provided a world name, the existing world needs to match or we need to find an existing backup
  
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
  echo "VERSIONED_VOLUME_BASE => ${VERSIONED_VOLUME_BASE}"
  echo "VERSIONED_WORLD_PATH => ${VERSIONED_WORLD_PATH}"
  
  echo "Inspection:"
  echo "FOUND_WORLD => ${FOUND_WORLD}"
  echo "WORLD_DATA_PRESENT => ${WORLD_DATA_PRESENT}"
  

  if [[ ${FORCE_WORLD_DATA_WRITE} -eq 0 && "${WORLD_DATA_PRESENT}" = "yes" && -n "${FOUND_WORLD}" && "${FOUND_WORLD}" = "${WORLD_NAME}" ]]; then     

    echo "World data found, and it matches the environment (FORCE_WORLD_DATA_WRITE=${FORCE_WORLD_DATA_WRITE} WORLD_DATA_PRESENT=${WORLD_DATA_PRESENT} FOUND_WORLD=${FOUND_WORLD} WORLD_NAME=${WORLD_NAME})"
    clear_session_lock

  elif [[ ${FORCE_WORLD_DATA_WRITE} -eq 1 || ("${WORLD_DATA_PRESENT}" = "no" || (-n "${FOUND_WORLD}" && "${FOUND_WORLD}" != "${WORLD_NAME}")) ]]; then 
    
    echo "World data not found, or the found world name doesn't match the environment, or we're forcing deployment (FORCE_WORLD_DATA_WRITE=${FORCE_WORLD_DATA_WRITE} WORLD_DATA_PRESENT=${WORLD_DATA_PRESENT} FOUND_WORLD=${FOUND_WORLD} WORLD_NAME=${WORLD_NAME})"
    
    if [[ -n "${SPEC_BACKUP_FILE}" && (-f ${SPEC_BACKUP_FILE} || -d ${SPEC_BACKUP_FILE}) ]]; then 
      echo "Using specified backup ${SPEC_BACKUP_FILE}"
      BACKUP_TO_LOAD="${SPEC_BACKUP_FILE}"
    fi 

    if [[ -z "${BACKUP_TO_LOAD}" ]]; then 
      echo "No backup specified, looking in backups folder"
      echo "Searching for a recent backup of ${WORLD_NAME} in backups/${VERSION}/${WORLD_NAME}"
      BACKUP_TO_LOAD=$(find "${PWD}/backups/${VERSION}/${WORLD_NAME}" -name "*.tar.gz" -type f 2>/dev/null | sort -n -r | head -n 1)
    fi

    if [[ -z "${BACKUP_TO_LOAD}" ]]; then 
      
      if [[ -n "${ALLOW_MIGRATION_FROM_OLD_VERSION}" ]]; then 
        echo "No backup found in backups folder, but the user has suggested migrating from version ${ALLOW_MIGRATION_FROM_OLD_VERSION}"
        echo "Searching for a recent backup of ${WORLD_NAME} in backups/${ALLOW_MIGRATION_FROM_OLD_VERSION}/${WORLD_NAME}"
        BACKUP_TO_LOAD=$(find "${PWD}/backups/${ALLOW_MIGRATION_FROM_OLD_VERSION}/${WORLD_NAME}" -name "*.tar.gz" -type f 2>/dev/null | sort -n -r | head -n 1)
      fi 
    fi 
    
    if [[ -z "${BACKUP_TO_LOAD}" ]]; then 
      echo "A backup could not be found"
      if [[ "${WORLD_DATA_PRESENT}" = "no" ]]; then 
        echo "No world data is here, so let's go ahead and let it generate some"
      else 
        echo "We don't know what to do!!"
        exit 1
        #clear_world_data
      fi 
    else
      echo "Loading backup ${BACKUP_TO_LOAD}"
      load "${BACKUP_TO_LOAD}"
    fi 

  elif [[ "${WORLD_DATA_PRESENT}" = "yes" && -z "${FOUND_WORLD}" ]]; then 

    fix_levelname_file

  else 

    echo "No expected convergence of state was observed"

  fi 

  #############################3
  #
  # mods 
  # 

  if [[ ${MODS} = "on" ]]; then 
    
    # copy mods out of mods/version/mods-installed to mods folder 
    target_platform_cmd "sudo rm -rvf ${VERSIONED_VOLUME_BASE}/mods/*"
    docker cp "mods/${VERSION}/mods-installed" minikube:"${VERSIONED_VOLUME_BASE}/mods/"
    target_platform_cmd "sudo mv ${VERSIONED_VOLUME_BASE}/mods/mods-installed/* ${VERSIONED_VOLUME_BASE}/mods"
    target_platform_cmd "sudo rm -rvf ${VERSIONED_VOLUME_BASE}/mods/mods-installed/"
  fi 

  #############################3
  #
  # environment
  # 

  PATCH_ENVIRONMENT=(VERSION WORLD_NAME GAMEMODE MOTD)

  if [[ "${TARGET_PLATFORM}" = "minikube" ]]; then 

    echo "Deleting and re-creating ${DEPLOYMENT_NAME_BASE} configmap from .env.."
    (kubectl get configmap ${DEPLOYMENT_NAME_BASE} >/dev/null 2>&1 && kubectl delete configmap ${DEPLOYMENT_NAME_BASE} || true) \
      && kubectl create configmap --from-env-file=.env ${DEPLOYMENT_NAME_BASE}
    
    if [[ "${VERSION}" = "1.16.5" ]]; then 
      kubectl patch configmap ${DEPLOYMENT_NAME_BASE} --patch "{\"data\": {\"JAVA_CONF\": \"-Dlog4j2.configurationFile=patch/log4j2112116.xml\"}}"
    fi 

    for PATCH_ENV in ${PATCH_ENVIRONMENT[@]}; do 
      kubectl patch configmap ${DEPLOYMENT_NAME_BASE} --patch "{\"data\": {\"${PATCH_ENV}\": \"${!PATCH_ENV}\"}}"
    done 

    # kubectl patch configmap ${DEPLOYMENT_NAME_BASE} --patch "{\"data\": {\"VERSION\": \"${VERSION}\"}}"
    # kubectl patch configmap ${DEPLOYMENT_NAME_BASE} --patch "{\"data\": {\"WORLD_NAME\": \"${WORLD_NAME}\"}}"
    # kubectl patch configmap ${DEPLOYMENT_NAME_BASE} --patch "{\"data\": {\"GAMEMODE\": \"${GAMEMODE}\"}}"
    # kubectl patch configmap ${DEPLOYMENT_NAME_BASE} --patch "{\"data\": {\"MOTD\": \"${MOTD}\"}}"
  
  elif [[ "${TARGET_PLATFORM}" = "docker" ]]; then 

    echo "Please modify docker-compose.yml to include the following as `environment`:"
    for PATCH_ENV in ${PATCH_ENVIRONMENT[@]}; do 
    echo "    - ${PATCH_ENV}=\${${PATCH_ENV}}"
    done 
    
  fi 

  #############################3
  #
  # deployment
  # 

  if [[ "${TARGET_PLATFORM}" = "minikube" ]]; then 
    
    echo "Creating ${DEPLOYMENT_NAME_BASE} deployment, and services.."
    YAML=$(cat ${MINECRAFT_TEMPLATE} | envsubst)
    if [[ ${SHOW_TEMPLATES} -eq 1 ]]; then 
      echo "${YAML}"
    fi 
    echo "${YAML}" | kubectl apply -f -
    
    kubectl rollout restart deployment ${DEPLOYMENT_NAME_BASE}
    
    SERVICE_NAME="${IMAGE}-service-${VERSION_HYPHEN}-${WORLD_NAME}"

    DEPLOY_SERVICES=$(minikube service list | grep ${SERVICE_NAME} -A 1 | grep -v mcrcon)

    export MINIKUBE_URL_CODE
    DEPLOY_MINIKUBE_URL=$([[ ${DEPLOY_SERVICES} =~ [0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}:([0-9]{5}) ]] \
      && echo ${BASH_REMATCH[0]} \
      && MINIKUBE_URL_CODE=$? \
      || (MINIKUBE_URL_CODE=$? && echo "")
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

  elif [[ "${TARGET_PLATFORM}" = "docker" ]]; then 

    docker-compose up --force-recreate -d $@

  fi 

  #############################3
  #
  # pull and prune backups
  # 

  [[ ! -d ${PWD}/backups/${VERSION}/${WORLD_NAME} ]] && mkdir -pv ${PWD}/backups/${VERSION}/${WORLD_NAME}
  
  clear_crontab_backup
  add_crontab_backup || return $?
}

function down() {

  #############################3
  #
  # deployment cleanup 
  # 

  if [[ "${TARGET_PLATFORM}" = "minikube" ]]; then 

    echo "Deleting configmap.."
    cat templates/minecraft_env.yaml | envsubst | kubectl delete -f - || echo "Env delete failed"
    echo "Deleting deployment and services.."
    cat ${MINECRAFT_TEMPLATE} | envsubst | kubectl delete -f - || echo "Deployment delete failed"
  
  elif [[ "${TARGET_PLATFORM}" = "docker" ]]; then 

    docker-compose down 

  fi 

  #############################3
  #
  # backup cron cleanup
  # 

  clear_crontab_backup
  
  export CLEAR_CRONTAB=1
  add_crontab_backup
  
  echo "WARNING - COMMENTED due to this command copies the whole damn folder from the volume / Copying the last of the backups:"
  echo "${BACKUP_CP_CMD} --> ${PWD}/backups/${VERSION}"

  # ${BACKUP_CP_CMD} ${PWD}/backups/${VERSION}/ || echo "Last backup copy failed"
  # docker cp "minikube:${VERSIONED_VOLUME_BASE}/backups/${WORLD_NAME}" "${PWD}/backups/${VERSION}/" || echo "Last backup copy failed"
}

function list() {

  docker-compose ps 
}

. common 
. .env 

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
export TARGET_PLATFORM=$(version_parameter target_platform)
export MODS=$(version_parameter mods)
export CRONTAB_TITLE="${DEPLOYMENT_NAME_BASE} ${TARGET_PLATFORM} world volume backup"
export CLEAR_CRONTAB=0
export IMAGE_TAG=${VERSION}
export MINECRAFT_TEMPLATE=templates/minecraft.yaml

# export WORLD_NAME=$(cat .jenv | jq -r ".worlds | .[] | select(.version == \"${VERSION}\") | .world_name")
# export GAMEMODE=$(cat .jenv | jq -r ".worlds | .[] | select(.version == \"${VERSION}\") | .gamemode")
# export TARGET_PLATFORM=$(cat .jenv | jq -r ".worlds | .[] | select(.version == \"${VERSION}\") | .target_platform")

export ORIGINAL_WORLD_NAME=${WORLD_NAME}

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

if [[ ${MODS} = on ]]; then
  MOTD=${MOTD}-mods
  IMAGE_TAG=${IMAGE_TAG}m
  MINECRAFT_TEMPLATE=templates/minecraft-mods.yaml
fi 

# -- change dots to hyphens for k8s standard domain naming, apparently only a problem for Service 
export VERSION_HYPHEN=${VERSION//./-}

if [[ "${TARGET_PLATFORM}" = "docker" ]]; then 
  VOLUME_BASE=${PWD}/live/volumes    
fi 

export VERSIONED_VOLUME_BASE=${VOLUME_BASE}-${WORLD_NAME}-${VERSION}

if [[ "${TARGET_PLATFORM}" = "minikube" ]]; then 
  export BACKUP_CP_CMD="docker cp minikube:${VERSIONED_VOLUME_BASE}/backups/${WORLD_NAME}"
elif [[ "${TARGET_PLATFORM}" = "docker" ]]; then 
  export BACKUP_CP_CMD="cp -anv \"${VERSIONED_VOLUME_BASE}/backups/${WORLD_NAME}\""
fi

if [[ "${ACTION}" = "up" ]]; then 
  up
elif [[ "${ACTION}" = "down" ]]; then 
  down || (echo "Deploy teardown failed ${ERRORMSG}")
fi 

# done 
