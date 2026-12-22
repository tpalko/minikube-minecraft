echo "Welcome to common.sh!"

function clear_crontab_backup() {

  echo "Removing crontab: ${CRONTAB_TITLE}"
  # crontab -l | awk "/^# ${CRONTAB_TITLE}$/{c=2;next} !(c&&c--)" | crontab -  
  crontab -l | sed "/# ${CRONTAB_TITLE}/,+1d" | crontab -
}

function get_crontab_cmd() {
  [[ -z "${VERSION}" || -z "${WORLD_NAME}" || -z "${BACKUP_CP_CMD}" || ! -f ${PWD}/cron ]] \
    && echo "Crontab command cannot be generated \
      (VERSION=${VERSION} WORLD_NAME=${WORLD_NAME} \
      BACKUP_CP_CMD=${BACKUP_CP_CMD} or ${PWD}/cron DNE)" \
    && return 1

  echo "VERSION=${VERSION} WORLD_NAME=\"${WORLD_NAME}\" \
    BACKUP_CP_CMD=\"${BACKUP_CP_CMD}\" CRONTAB_TITLE=\"${CRONTAB_TITLE}\" \
    REMOVE_SELF=\"${CLEAR_CRONTAB}\" ${PWD}/cron"
}

function add_crontab_backup() {
  
  [[ $# -gt 0 && $1 = clear ]] \
    && export CLEAR_CRONTAB=1

  echo "Adding crontab: ${CRONTAB_TITLE}"
  CRONTAB_CMD=$(get_crontab_cmd) || return $?

  clear_crontab_backup

  printf "$(crontab -l) \n\
# ${CRONTAB_TITLE} \n\
*/15 * * * * ${CRONTAB_CMD} \n" | crontab -

  CLEAR_CRONTAB=0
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

export COMMON_PY
if [[ -f ../scripts/common.py ]]; then 
  COMMON_PY=../scripts/common.py
elif [[ -f ./scripts/common.py ]]; then 
  COMMON_PY=./scripts/common.py
else 
  echo "No common.py!"
  exit 1
fi 

function menu() {

  $COMMON_PY print_menu

  read SEL 

  if [[ -z "${SEL}" ]]; then 
    SEL=$($COMMON_PY select_default)
  fi 

  VER_WOR=$($COMMON_PY select_menu ${SEL})

  export VERSION=${VER_WOR%%,*}
  export WORLD_NAME=${VER_WOR##*,}
}

function version_gte() {
    [ "$1" = "$(printf '%s\n%s' "$1" "$2" | sort -V | tail -n1)" ]
}

export -f version_gte

function lookup_version() {
  cat .versions | jq -r ".versions | .[] \
    | select(.type == \"${SERVER_TYPE}\" and .version == \"${VERSION}\")"
}

function lookup_version_hash() {
  lookup_version | jq -j ".hash"  
}

function lookup_version_versionset() {
  lookup_version | jq -j ".versionset"
}

function lookup_version_url() {
  lookup_version | jq -j ".url"
}

function lookup_version_image_tag() {
  cat .versions | jq -r ".versions | .[] \
    | select(.version == \"${VERSION}\") | .image_tag"
}

function version_parameter() {
  PARAMETER=$1
  cat .worlds | jq -r ".worlds | .[] \
    | select(.version == \"${VERSION}\" and .world_name == \"${WORLD_NAME}\") \
    | .${PARAMETER}"
}

function target_platform_cmd() {
  local CMD="$1"
  #echo "Executing on \"${TARGET_PLATFORM}\": ${CMD}"
  case ${TARGET_PLATFORM} in 
    minikube)       # -- docker exec -it would also work
                    # -- but minikube ssh abstracts the docker container name
                    minikube ssh "${CMD}"
                    ;;
    k3s)            pushd ${VAGRANT_HOME} >/dev/null \
                      && vagrant ssh -c "sudo -i ${CMD}" \
                      && popd >/dev/null
                    ;;
    *)              eval ${CMD}
                    ;;
  esac                 
}

WORLD_ARRAY=$($COMMON_PY print_world_array)
VERSION_ARRAY=$($COMMON_PY print_version_array)

# WORLD_ARRAY=($(cat .worlds | jq -rj ".worlds | .[] | (.version,\",\",.world_name,\" \")"))
# echo "Found ${#WORLD_ARRAY[@]} worlds"

# VERSION_ARRAY=($(cat .versions | jq -rj ".versions | .[] | (.version,\" \")"))
# echo "Found ${#VERSION_ARRAY[@]} versions"

# for VERSION_WORLD in ${WORLD_ARRAY[@]}; do 
#   LOOP_VERSION=${VERSION_WORLD%%\,*}
#   LOOP_WORLD=${VERSION_WORLD##*\,}
#   echo "\"${LOOP_WORLD}\" at version ${LOOP_VERSION}"
# done 

echo "common.sh sourced"