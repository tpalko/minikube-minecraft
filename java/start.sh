#!/bin/bash 

. ./scripts/backup.sh

schedule_backup

(sleep 60 && make_operators) &

export ENTRIES=(
  rcon.port=25575
  rcon.password=${RCON_PASSWORD}
  enable-rcon=true
  activate-cheats=${ACTIVATE_CHEATS}
  allow-cheats=${ALLOW_CHEATS}
  allow-flight=${ALLOW_FLIGHT}
  gamemode=${GAMEMODE}
  difficulty=${DIFFICULTY}
  motd=${MOTD}
  keep-inventory=${KEEP_INVENTORY}
  level-name=${WORLD_NAME}
  debug=${DEBUG}
  server-ip=0.0.0.0
  show-coordinates=${SHOW_COORDINATES}
  enforce-secure-profile=${ENFORCE_SECURE_PROFILE}
)

cd ${HOME}/server

fix_properties

echo "Where is log4j2*.xml?"
find . -name "log4j2*.xml"

echo "I am $(whoami) / $(id)"

cd ${HOME}
echo "Current folder: $(pwd)"
echo "Contents:"
ls -alrth
du -hd 3
cd ${HOME}/server
echo "Current folder: $(pwd)"
echo "Contents:"
ls -alrth 
cd ${HOME}/server/${WORLD_NAME}
echo "Current folder: $(pwd)"
echo "Contents:"
ls -alrth

cd ${HOME}/server 

XMS_INITIAL_MEMORY=${XMS_INITIAL_MEMORY:=1024M}
XMX_MAX_MEMORY=${XMX_MAX_MEMORY:=1024M}

echo "Starting server.."

if [[ ${MODS} = "on" ]]; then 
  ./run.sh 
else 
  # JAVA_CMD="java -cp \"./*:./patch/*\" ${JAVA_CONF} -Djavax.net.ssl.trustStorePassword=changeit -Xmx1024M -Xms1024M -jar server.jar"
  java -cp "./*:./patch/*" ${JAVA_CONF} -Djavax.net.ssl.trustStorePassword=changeit -Xmx${XMX_MAX_MEMORY} -Xms${XMS_INITIAL_MEMORY} -jar server.jar
  # echo ${JAVA_CMD}
  # ${JAVA_CMD}
fi 

