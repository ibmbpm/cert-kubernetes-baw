#!/bin/bash

###############################################################################
#
# Licensed Materials - Property of IBM
#
# (C) Copyright IBM Corp. 2021. All Rights Reserved.
#
# US Government Users Restricted Rights - Use, duplication or
# disclosure restricted by GSA ADP Schedule Contract with IBM Corp.
#
###############################################################################
## This files contains various functions that contain messages used in the scripts
#CUR_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
#PARENT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )/.." && pwd )"
# Import common utilities and environment variables
# source ${CUR_DIR}/common.sh


function displayUpgradeOperatorMessage() {
  local tmp_message=$1
  local tmp_target_project_name=$2
  local tmp_original_cp4ba_csv_ver=$3
  warning "$tmp_message"
  echo "${YELLOW_TEXT}[ATTENTION]:${RESET_TEXT} You can run follow command to try upgrade again after fixing the issue of IBM Cloud Pak foundational services."
  echo "           ${GREEN_TEXT}# ./baw-deployment.sh -m upgradeOperator -n $tmp_target_project_name --cpfs-upgrade-mode <migration mode> --original-cp4ba-csv-ver <cp4ba-csv-version-before-upgrade>${RESET_TEXT}"
  echo "           Usage:"
  echo "           --cpfs-upgrade-mode     : The migration mode for IBM Cloud Pak foundational services, the valid values [shared2shared/shared2dedicated/dedicated2dedicated]"
  echo "           --original-cp4ba-csv-ver: The version of csv for CP4BA operator before upgrade such as $tmp_original_cp4ba_csv_ver"
  echo "           Example command: "
  echo "           # ./baw-deployment.sh -m upgradeOperator -n $tmp_target_project_name --cpfs-upgrade-mode dedicated2dedicated --original-cp4ba-csv-ver $tmp_original_cp4ba_csv_ver"
}

function displayEdbMigrationRetryMessage() {
  local tmp_phase_name=$1
  local tmp_target_project_name=$2
  local tmp_original_cp4ba_csv_ver=$3
  warning "EDB to IBM CloudNativePG migration failed at phase: $tmp_phase_name"
  echo "${YELLOW_TEXT}[ATTENTION]:${RESET_TEXT} You can run the following command to retry the migration after fixing the issue."
  echo "           ${GREEN_TEXT}# ./baw-deployment.sh -m upgradeOperator -n $tmp_target_project_name --original-cp4ba-csv-ver <cp4ba-csv-version-before-upgrade>${RESET_TEXT}"
  echo "           Usage:"
  echo "           --original-cp4ba-csv-ver: The version of CSV for CP4BA operator before upgrade such as $tmp_original_cp4ba_csv_ver"
  echo "           Example command: "
  echo "           # ./baw-deployment.sh -m upgradeOperator -n $tmp_target_project_name --original-cp4ba-csv-ver $tmp_original_cp4ba_csv_ver"
  echo ""
  info "The EDB to IBM CloudNativePG migration will automatically resume from the failed phase."
  echo
  info " Migration state is tracked in ConfigMap: edb-cnpg-migration"
}

# Function to display the manual steps for StrimziPodset Update
function displayManualStrimziPodsetPatchingMessage(){
  local operator_namespace=$1
  local services_namespace=$2

  echo "=============================================================================================="
  echo " ${YELLOW_TEXT}[IMPORTANT] Manual Steps to Patch Kafka StrimziPodSet Resource:${RESET_TEXT}"
  echo "=============================================================================================="
  echo
  echo "1. Verify the Events Operator is running:"
  echo "     ${CLI_CMD} get pods -n ${operator_namespace} | grep ibm-events-operator"
  echo
  echo "2. Check the StrimziPodSet exists:"
  echo "     ${CLI_CMD} get strimzipodsets.core.ibmevents.ibm.com iaf-system-kafka -n ${services_namespace}"
  echo
  echo "3. Get the current kafka version annotation:"
  echo "     KAFKA_VERSION=\$(${CLI_CMD} get strimzipodsets.core.ibmevents.ibm.com iaf-system-kafka -n ${services_namespace} -o jsonpath='{.metadata.annotations.strimzi\.io/kafka-version}')"
  echo
  echo "4. Apply the patch manually:"
  echo "     ${CLI_CMD} patch strimzipodsets.core.ibmevents.ibm.com iaf-system-kafka -n ${services_namespace} --type=merge -p \"{\\\"metadata\\\":{\\\"annotations\\\":{\\\"strimzi.io/kafka-version\\\":null,\\\"ibmevents.ibm.com/kafka-version\\\":\\\"\$KAFKA_VERSION\\\"}}}\""
  echo
  echo "5. If there are issues with patching the iaf-system-kafka strimzipodset, you must reach out to the IBM CloudPak Foundation Services Team for further assistance."
  echo
  echo "================================================================================"
}
