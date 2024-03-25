function clear_crontab_backup() {

  echo "Removing crontab: ${CRONTAB_TITLE}"
  # crontab -l | awk "/^# ${CRONTAB_TITLE}$/{c=2;next} !(c&&c--)" | crontab -  
  crontab -l | sed "/# ${CRONTAB_TITLE}/,+1d" | crontab -
}

function lookup_version_hash() {
  cat .versions | jq -r ".versions | .[] | select(.version == \"${VERSION}\") | .hash"
}

function version_parameter() {
  PARAMETER=$1
  cat .jenv | jq -r ".worlds | .[] | select(.version == \"${VERSION}\" and .world_name == \"${WORLD_NAME}\") | .${PARAMETER}"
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

VERSION_ARRAY=($(cat .jenv | jq -rj ".worlds | .[] | (.version,\",\",.world_name,\" \")"))
echo "Found ${#VERSION_ARRAY[@]} worlds"

# for VERSION_WORLD in ${VERSION_ARRAY[@]}; do 
#   LOOP_VERSION=${VERSION_WORLD%%\,*}
#   LOOP_WORLD=${VERSION_WORLD##*\,}
#   echo "\"${LOOP_WORLD}\" at version ${LOOP_VERSION}"
# done 
