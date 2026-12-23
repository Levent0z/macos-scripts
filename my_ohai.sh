#! /bin/env/bash

alias ohai-list-dev-vm='~/bitbucket/oda/oda-dev-resources/scripts/list-dev-vm-ip.sh'

alias ohai-ssh-dev-vm='ssh devdigital.phx.dev-vm.10.190.1.93' 
alias ohai-which="alias | grep -E '^ohai'"

alias ohai-auth='~/dev/ohai_clinical/nursing-service/scripts/getAuthToken.sh'

alias standup='pushd "$HOME/bitbucket/loz/playground/packages/randomize" >/dev/null  && (cat team.txt | ./randomize.js $(date -u +"%Y%m%d")); popd >/dev/null'

alias nui='pushd "$HOME/dev/ohai_clinical/nursing-ui"'

function kube-env() {
    if [ -z "$KUBECONFIG" ]; then
        echo "Env var KUBECONFIG isn't set. Did you forget to source exports.sh?"
        return 1
    fi

    local login_response
    printf 'Run oci-login-iad-oc1 before proceeding? [y/N] '
    read -r login_response || return 1
    case "$login_response" in
        [yY]|[yY][eE][sS]) oci-login-iad-oc1 || return $? ;;
    esac

    pd ~/bitbucket/oda/bots-terraform/scripts

    local DOMAIN
    if [ -z "$1" ]; then
        DOMAIN=nmqar
    else
        DOMAIN="$1"
    fi

    local CLUSTER
    case "$DOMAIN" in
        nmqar|NMQAR) CLUSTER=dc-cluster-8-iad-1 ;;
        nmdev|NMDEV) CLUSTER=dc-cluster-9-iad-1 ;;
    esac

    if [ -z "$CLUSTER" ]; then
        echo "Unsupported domain $DOMAIN"
        return 1;
    fi

    ./update_kubeconfig.sh -p oc1 -r us-ashburn-1 -t dc -c "$CLUSTER"
    kubectl port-forward -n caa-conversational-search svc/caa-conversational-search 8012:80
}
