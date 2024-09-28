function clear_crontab_backup() {

  echo "Removing crontab: ${CRONTAB_TITLE}"
  # crontab -l | awk "/^# ${CRONTAB_TITLE}$/{c=2;next} !(c&&c--)" | crontab -  
  crontab -l | sed "/# ${CRONTAB_TITLE}/,+1d" | crontab -
}

function menu() {

  ../scripts/./common.py print_menu

  read SEL 

  if [[ -z "${SEL}" ]]; then 
    SEL=$(../scripts/./common.py select_default)
  fi 

  VER_WOR=$(../scripts/./common.py select_menu ${SEL})

  export VERSION=${VER_WOR%%,*}
  export WORLD_NAME=${VER_WOR##*,}
}

function lookup_version_hash() {
  cat .versions | jq -r ".versions | .[] | select(.type == \"${SERVER_TYPE}\" and .version == \"${VERSION}\") | .hash"
}

function lookup_version_versionset() {
  cat .versions | jq -r ".versions | .[] | select(.type == \"${SERVER_TYPE}\" and .version == \"${VERSION}\") | .versionset"
}

function version_parameter() {
  PARAMETER=$1
  cat .worlds | jq -r ".worlds | .[] | select(.version == \"${VERSION}\" and .world_name == \"${WORLD_NAME}\") | .${PARAMETER}"
}

function target_platform_cmd() {
  local CMD="$1"
#   echo "Executing on \"${TARGET_PLATFORM}\": ${CMD}"
  case ${TARGET_PLATFORM} in 
    minikube)   minikube ssh "${CMD}"
                ;;
    docker)     ${CMD}
                ;;
  esac                 
}

WORLD_ARRAY=$(../scripts/./common.py print_world_array)
VERSION_ARRAY=$(../scripts/./common.py print_version_array)

# WORLD_ARRAY=($(cat .worlds | jq -rj ".worlds | .[] | (.version,\",\",.world_name,\" \")"))
# echo "Found ${#WORLD_ARRAY[@]} worlds"

# VERSION_ARRAY=($(cat .versions | jq -rj ".versions | .[] | (.version,\" \")"))
# echo "Found ${#VERSION_ARRAY[@]} versions"

# for VERSION_WORLD in ${WORLD_ARRAY[@]}; do 
#   LOOP_VERSION=${VERSION_WORLD%%\,*}
#   LOOP_WORLD=${VERSION_WORLD##*\,}
#   echo "\"${LOOP_WORLD}\" at version ${LOOP_VERSION}"
# done 
