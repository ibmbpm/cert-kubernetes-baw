#!/bin/bash
# set -x
###############################################################################
#
# Licensed Materials - Property of IBM
#
# (C) Copyright IBM Corp. 2025. All Rights Reserved.
#
# US Government Users Restricted Rights - Use, duplication or
# disclosure restricted by GSA ADP Schedule Contract with IBM Corp.
#
###############################################################################


# This file is a helper script used to store all functions that are used by the baw-deployment.sh when the Gateway API flag is passed
# Example : baw-deployment.sh -m generateGatewayAPITemplate -n <baw-namespace> --platform rancher

#### Start - Functions being called by the generate_gateway_api_templates function ####

# function used to generate the Gateway API templates for Rancher/Traefik
function generate_rancher_gateway_api_templates(){
    info "Generating Gateway API files required for a BAW Standalone deployment on Rancher/Traefik..."
    printf "\n"
    echo "${RED_TEXT}[WARNING]${RESET_TEXT}: ${YELLOW_TEXT}Before proceeding, make sure the ZenService CR is ready: kubectl get ZenService ${RESET_TEXT}"
    echo "${RED_TEXT}[WARNING]${RESET_TEXT}: ${YELLOW_TEXT}Ensure Traefik v3 is installed and the kubernetesGateway provider is enabled${RESET_TEXT}"
    attempt=0

    while (( attempt < 3 )); do
        read -rp "Confirm if you want to proceed with generating Gateway API templates required for a BAW Standalone deployment on Rancher (Yes/No, default: No): " answer
        answer=$(echo "$answer" | tr '[:upper:]' '[:lower:]')  # Convert to lowercase

        if [[ -z "$answer" || "$answer" == "no" || "$answer" = "n" ]]; then
            echo "Gateway API templates for a BAW Standalone deployment will not be created. Exiting the script.."
            exit
        elif [[ "$answer" == "yes" ||  "$answer" == "y" ]]; then
            info "Proceeding with the generation of Gateway API templates for a BAW Standalone deployment on Rancher"
            break
        else
            echo "Invalid input. Please enter 'yes' or 'no'."
        fi

        ((attempt++))
    done
    if [[ "$attempt" == 3 ]]; then
        error "maximum number of incorrect answers exceeded, exiting..."
        exit
    fi

    source $BAW_CNCF_FOLDER/baw-utils.sh
    source $BAW_CNCF_FOLDER/baw-generate-gateway-api-rancher.sh
    rm -rf $GENERATED_GATEWAY_API_FILE_FOLDER >/dev/null 2>&1
    mkdir -p $GENERATED_GATEWAY_API_FILE_FOLDER >/dev/null 2>&1
    baw_rancher_generate_gateway_api "$TARGET_PROJECT_NAME" "$GENERATED_GATEWAY_API_FILE_FOLDER/gateway-api-rancher.yaml"

    printf "\n"
    success "The Gateway API files have been created successfully at: ${GREEN_TEXT}$GENERATED_GATEWAY_API_FILE_FOLDER/${RESET_TEXT}"
    printf "\n"
    info "${YELLOW_TEXT}Next Steps:${RESET_TEXT}"
    if [[ "${INCLUDE_KAFKA:-false}" == "true" ]]; then
        local _cr_name="${ICP4A_CR_NAME:-}"
        if [[ -z "${_cr_name}" ]]; then
            _cr_name=$(kubectl get icp4acluster -n "$TARGET_PROJECT_NAME" --no-headers --ignore-not-found 2>/dev/null | awk '{print $1}' | head -1)
        fi
        echo "  ${YELLOW_TEXT}0. [IMPORTANT] Kafka sc_ingress_type:${RESET_TEXT}"
        echo "     Ensure your ICP4ACluster CR has sc_ingress_type: loadbalancer if you want"
        echo "     Kafka routed through the Gateway API LoadBalancer:"
        if [[ -n "${_cr_name}" ]]; then
            echo "     ${GREEN_TEXT}kubectl patch icp4acluster ${_cr_name} -n $TARGET_PROJECT_NAME --type=merge \\"
        else
            echo "     ${GREEN_TEXT}kubectl patch icp4acluster <CR_NAME> -n $TARGET_PROJECT_NAME --type=merge \\"
        fi
        echo "       -p '{\"spec\":{\"shared_configuration\":{\"sc_ingress_type\":\"loadbalancer\"}}}'${RESET_TEXT}"
        printf "\n"
    fi
    echo "  1. Review the Gateway API manifest:"
    echo "     ${GREEN_TEXT}cat $GENERATED_GATEWAY_API_FILE_FOLDER/gateway-api-rancher.yaml${RESET_TEXT}"
    printf "\n"
    echo "  2. Apply the Gateway API resources:"
    echo "     ${GREEN_TEXT}kubectl apply -f $GENERATED_GATEWAY_API_FILE_FOLDER/gateway-api-rancher.yaml${RESET_TEXT}"
    printf "\n"
    echo "  3. Monitor Gateway provisioning:"
    echo "     ${GREEN_TEXT}kubectl get gateway baw-gateway -n $TARGET_PROJECT_NAME -w${RESET_TEXT}"
    printf "\n"
    echo "  4. Verify HTTPRoutes are attached (all should show Accepted=True, Resolved=True):"
    echo "     ${GREEN_TEXT}kubectl get httproute -n $TARGET_PROJECT_NAME${RESET_TEXT}"
    printf "\n"
    echo "  5. Configure DNS with the Gateway address"
    printf "\n"
    echo "  6. Verify Traefik is routing traffic:"
    echo "     ${GREEN_TEXT}kubectl logs -n traefik -l app.kubernetes.io/name=traefik --tail=50${RESET_TEXT}"
    printf "\n"
    echo "  7. Delete the default zen-ingress to ensure everything works smoothly:"
    echo "     ${GREEN_TEXT}kubectl delete ingress zen-ingress -n $TARGET_PROJECT_NAME${RESET_TEXT}"
    printf "\n"
    exit
}

#### END - Functions being called by the generate_gateway_api_templates function ####

# The main function that calls the platform specific Gateway API generation function
function generate_gateway_api_templates(){
    if [[ "$GATEWAY_API_PLATFORM" == "rancher" ]]; then
        generate_rancher_gateway_api_templates
    else
        error "Invalid platform specified. Only 'rancher' is supported in this release."
        exit 1
    fi
}

# Made with Bob
