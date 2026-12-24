#!/bin/bash
CWD=$(dirname -- "$( readlink -f -- "${BASH_SOURCE:-$0}"; )")

# find latest LDI NiFi processors version
LDI_PROCESSORS_GROUPPATH=org/openldes/ldi/nifi
LDI_PROCESSORS_ARTIFACT=ldi-processors-bundle
LDI_REPOSITORY_BASE=https://central.sonatype.com/repository/maven-snapshots
LDI_PROCESSORS_BASE=${LDI_REPOSITORY_BASE}/${LDI_PROCESSORS_GROUPPATH}/${LDI_PROCESSORS_ARTIFACT}

# export version for envsubst below
export LDI_PROCESSORS_VERSION=$(curl -s "${LDI_PROCESSORS_BASE}/maven-metadata.xml" | sed -n 's:.*<latest>\(.*\)</latest>.*:\1:p')

# find LDI NiFi processors bundle download location (latest timestamped snapshot of the nar-bundle)
LDI_PROCESSORS_SNAPSHOT=$(curl -s "${LDI_PROCESSORS_BASE}/${LDI_PROCESSORS_VERSION}/maven-metadata.xml" | tr -d ' \n' | grep -o '<classifier>nar-bundle</classifier><extension>jar</extension><value>[^<]*' | sed 's:.*<value>::')
LDI_PROCESSORS_BUNDLE_URI=${LDI_PROCESSORS_BASE}/${LDI_PROCESSORS_VERSION}/${LDI_PROCESSORS_ARTIFACT}-${LDI_PROCESSORS_SNAPSHOT}-nar-bundle.jar

# download and unpack the NAR files
LDI_PROCESSORS_BUNDLE_ARCHIVE=$CWD/temp/ldi-processors-bundle.jar
curl -s $LDI_PROCESSORS_BUNDLE_URI --output $LDI_PROCESSORS_BUNDLE_ARCHIVE
cd $CWD/temp && unzip -q -j $LDI_PROCESSORS_BUNDLE_ARCHIVE */*.nar
rm $LDI_PROCESSORS_BUNDLE_ARCHIVE

# create workflow definition from template
WORKFLOW_DEFINITION=$CWD/nifi-workflow.json
envsubst < $CWD/workbench/template.json > $WORKFLOW_DEFINITION

# launch all systems
LOCALHOST=$(hostname)
export HOSTNAME=${HOSTNAME:-$LOCALHOST}
docker compose up -d --wait

# configure the server
sh $CWD/server/seed.sh

# generate client ID
CLIENT=$(uuidgen)

# export all docker environment variables
export $(grep -v '^#' $CWD/.env | xargs)

# request access token
TOKEN=`curl -s -k -X POST "https://localhost:8443/nifi-api/access/token" -H "Content-Type: application/x-www-form-urlencoded" --data-urlencode "username=$NIFI_USER" --data-urlencode "password=$NIFI_PWD"` && export TOKEN

# upload the workflow
WORKFLOW=`curl -s -k -X POST "https://localhost:8443/nifi-api/process-groups/root/process-groups/upload" -H "Authorization: Bearer $TOKEN" -F "groupName=\"nifi-workflow\"" -F "positionX=\"0\"" -F "positionY=\"0\"" -F "clientId=\"$CLIENT\"" -F "file=@\"$WORKFLOW_DEFINITION\""` && export WORKFLOW

# delete the workflow definition
rm $WORKFLOW_DEFINITION

# extract workflow uri and id
WORKFLOW_URI=`echo $WORKFLOW | egrep -i 'https[^"]+' -o` && export WORKFLOW_URI
WORKFLOW_ID=`echo $WORKFLOW_URI | egrep -i '[^/]+$' -o` && export WORKFLOW_ID

# start the workflow
curl -s -k -X PUT "https://localhost:8443/nifi-api/flow/process-groups/$WORKFLOW_ID" -H "Content-Type: application/json" -H "Authorization: Bearer $TOKEN" -d "{\"id\":\"$WORKFLOW_ID\",\"state\":\"RUNNING\"}"

# check NiFi HTTP listener is ready
READY='' && while [ "$READY" = "OK" ] ; do sleep 1; READY=$(curl -f -s http://localhost:9005/observations/healthcheck); done
