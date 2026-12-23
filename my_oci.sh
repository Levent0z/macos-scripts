#! /bin/env/bash

alias bb='cd ~/bitbucket'
alias scm='cd ~/scm'
alias oda='cd ~/bitbucket/oda'
alias soda='cd ~/scm/oda'
alias ohai='cd ~/scm/ohai_clinical'
alias omo='cd ~/scm/omo'
alias dev='cd ~/dev/ohai_clinical'

# Load the installed PIN helper or run setup on first use in an interactive shell.
if [[ $- == *i* ]] && ! typeset -f pin >/dev/null; then
    if [[ -r "$HOME/.config/scm-pin/shell.sh" ]]; then
        source "$HOME/.config/scm-pin/shell.sh"
    elif [[ -r "$HOME/bitbucket/loz/notes/Oracle/yubikey-script.sh" ]]; then
        source "$HOME/bitbucket/loz/notes/Oracle/yubikey-script.sh"
    fi
fi

alias oci-login-iad="oci session authenticate --region us-ashburn-1 --profile-name default --tenancy-name bmc_operator_access"
alias oci-login-phx="oci session authenticate --region us-phoenix-1 --profile-name default --tenancy-name bmc_operator_access"
alias oci-login-IAD="oci session authenticate --region us-ashburn-1 --profile-name DEFAULT --tenancy-name bmc_operator_access"
alias oci-login-PHX="oci session authenticate --region us-phoenix-1 --profile-name DEFAULT --tenancy-name bmc_operator_access"


alias oci-login-iad-oc1="oci session authenticate --region us-ashburn-1 --profile-name oc1 --tenancy-name bmc_operator_access"
alias oci-login-phx-oc1="oci session authenticate --region us-phoenix-1 --profile-name oc1 --tenancy-name bmc_operator_access"

# Use this for devops-ui-service development
alias oci-refresh-iad="oci session refresh --profile default || oci-login-iad"
alias oci-refresh-phx="oci session refresh --profile default || oci-login-phx"
alias oci-refresh-IAD="oci session refresh --profile DEFAULT || oci-login-iad"
alias oci-refresh-PHX="oci session refresh --profile DEFAULT || oci-login-phx"
alias oci-refresh-iad-oc1="oci session refresh --profile oc1 || oci-login-iad-oc1"
alias oci-refresh-phx-oc1="oci session refresh --profile oc1 || oci-login-phx-oc1"

function oci-login() {
    if [[ -z "$1" ]]; then 
        echo 'Please provide the session name optionally followed by a region  (e.g. us-ashburn-1, default: us-phoenix-1)'
        return 1
    fi

    local PROFILE="$1"
    local REGION="${2:-us-phoenix-1}"

    if ! oci session refresh --profile "$PROFILE"; then 
        oci session authenticate --region "$REGION" --profile-name "$PROFILE" --tenancy-name bmc_operator_access
    fi
}

function oci-list-comments() {
    if [[ -z "$1" ]]; then 
        echo 'Please provide the pull request ID (e.g. ocid1.devopspullrequest.....)'
        return 1
    fi

    local PR_ID="$1"

    # This will automatically try to refresh the "CLI" profile
    oci devops pull-request-comment list-pull-request-comments --pull-request-id "$PR_ID" --all  --auth security_token
}

alias oci-int="oci -i --config-file '~/.oci/config' --profile default --auth security_token"

alias oci-token="ssh operator-access-token.svc.ad1.r2 'generate --mode jwt'"
alias oci-token-copy="ssh operator-access-token.svc.ad1.r2 'generate --mode jwt' | pbcopy"

## python -m pip install pyhocon
## This won’t catch missing or broken substitutions. You can specify them as env variables and remove "resolve=False"
alias oci-validate-build='python -c "from pyhocon import ConfigFactory; ConfigFactory.parse_file(\"ocibuild.conf\", resolve=False); print(\"HOCON OK\")"'

## Bastion URL format "bastion-{ad}.rb.{region}.{oci_iaas_domain_name}"

# shellcheck disable=SC2139
alias oci-ssh-r1="ssh -o PKCS11Provider=none $USER@bastion-ad1.rb.r1.oci.oracleiaas.com"
# shellcheck disable=SC2139
alias oci-get-tls-ca-bundle-r1="scp -o PKCS11Provider=none $USER@bastion-ad1.rb.r1.oci.oracleiaas.com:/etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem ."
# shellcheck disable=SC2139
alias oci-get-tls-ca-bundle-phx="scp -o PKCS11Provider=none $USER@bastion-ad1.rb.us-phoenix-1.oci.oracleiaas.com:/etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem ."

alias oci-ls="alias | grep -E '^oci'"
alias oci-which="alias | grep -E '^oci'"

## Add omni-curl (download zip from https://artifactory.oci.oraclecorp.com/libs-release/oracle/cloud/bots/omni-curl)
export PATH=/Users/loz/tools/omni-curl-97-d18ea0c6c12/bin:$PATH

## This is for the playground/packages/backup script
export BACKUP_DESTINATION=/Users/loz/Documents/backup

source "$HOME/tools/secret-service-cli/shellconfig"

# https://confluence.oraclecorp.com/confluence/display/RBMC/Oracle+DB+setup+In+Local
alias odb-start='colima start --memory 8 --arch x86_64'

alias bastion-r1='ssh bastion-ad1.rb.r1.oci.oracleiaas.com'

function oci-get() {
    local PROFILE='DEFAULT'
    local URI=$1
    oci raw-request --target-uri "$URI" --http-method GET --profile "$PROFILE" --auth security_token | jq
}

function oci-post() {
    local PROFILE='DEFAULT'
    local URI=$1
    local JSON=$2
    if [[ -z "$JSON" ]]; then
        echo JSON must be specified "$JSON".
        return
    fi
    oci raw-request --target-uri "$URI" --http-method POST --profile "$PROFILE" --auth security_token --request-body "$JSON" | jq
}

function oci-post-file() {
    local PROFILE='DEFAULT'
    local URI=$1
    local JSON_PATH=$2
    oci raw-request --target-uri "$URI" --http-method POST --profile "$PROFILE" --auth security_token --request-body "file://$JSON_PATH" | jq
}

# temporary values, don't depend on them
export tmpRBCS1='https://rbcentral-staging.oci.oraclecorp.com/20211201/rbc/tasks/count'
export tmpRBCS2='https://rbcentral-staging.oci.oraclecorp.com/20211201/rbc/subscription/teamView'


alias dope-run='oci-refresh && pushd "$HOME/bitbucket/dope/devops-ui-service/devops-ui-service" && ./run.sh config/user.conf --debug; popd'


get_kiab() {
    if (which kiab > /dev/null) && [[ "$1" != '--force' ]]; then
        echo 'kiab is already in path - skipping.'
        return 0
    fi

    local pkgroot
    pkgroot="$(pwd)"
    local kiab_cli_version=0.1.31    
    local kiab_local_dir="${pkgroot}/kiab"
    local kiab_cli_bin="${pkgroot}/kiab/bin/kiab"
    local kiab_cli_filename="kiab-cli-${kiab_cli_version}.tgz"

    if [[ ! -f "$kiab_cli_bin" ]] || [[ "$1" == '--force' ]]; 
    then    
        echo "This will download kiab version $kiab_cli_version to $kiab_local_dir and extract it to $kiab_cli_bin, and add it to the PATH."
        echo -n 'Continue? (Y/n) '
        read RESP
        [[ "$RESP" == 'n' ]] || [[ "$RESP" == 'N' ]] && echo 'Skipped.' && return 0

        # Check if the kiab-cli is present
        if [ ! -f "$kiab_cli_bin" ]; then
            mkdir -p "${kiab_local_dir}"
            echo 'Downloading...'
            curl -# https://artifactory.oci.oraclecorp.com/kiev-generic-local/com/oracle/pic/kiev/kiab-cli/${kiab_cli_version}/${kiab_cli_filename} -o "${kiab_local_dir}"/${kiab_cli_filename}
            echo 'Extracting...'
            tar --strip-components=1 -C "${kiab_local_dir}" -xzf  "${kiab_local_dir}"/${kiab_cli_filename}
        fi
    fi

    echo 'Adding to the PATH...'
    export PATH=${PATH}:"${kiab_local_dir}/bin"
    echo 'Done.'
    return 0
}


## Git Fetch Upstream
function sgfu() {
    scm-git checkout master && scm-git fetch upstream && scm-git rebase upstream/master
}

## Git Fetch Origin
function sgfo() {
    scm-git checkout master && scm-git fetch origin && scm-git rebase origin/master
}


function scm-repos() {   
    oci-refresh-phx

    local CONFIG_FILE="$HOME/.oci/config"
    local PROFILE='DEFAULT'
    local OHAI_CLINICAL_PROJECT_ID='ocid1.devopsproject.oc1.phx.amaaaaaaw4vcxbyajigjxw7wlnhgturi5657fi6yi2m3u44s3gvxwyy7zpfa' 
    local PROJECT_ID="$OHAI_CLINICAL_PROJECT_ID"
    oci devops repository list --project-id "$PROJECT_ID" --config-file "$CONFIG_FILE" --profile "$PROFILE" --auth security_token --output json --all | jq -r '.data.items[].name' | sort

    # To filter output, you can do for example:
    # scm-repos | grep -E -- '-ui$'
}

function scm-clone() {
    if [[ -z "$1" ]]; then
        echo 'Please provide project name (e.g. OHAI_CLINICAL, ODA, ...) as the first argument'
        return 1
    fi
    if [[ -z "$2" ]]; then
        echo 'Please provide repo name (e.g. cdaf-mobile-ui, ...) as the second argument'
        return 1
    fi

    git clone "ssh://oci.private.devops.scmservice.us-phoenix-1.oci.oracleiaas.com/namespaces/axuxirvibvvo/projects/$1/repositories/$2"
}


function scm-clone-ui-repos() {
    if [[ -z "$1" ]]; then
        echo 'Please provide project name (e.g. OHAI_CLINICAL, ODA, ...) as the first argument'
        return 1
    fi

    local project="$1"

    scm-repos | grep -E -- '-ui$' | head -1 | while IFS= read -r repo; do
        [[ -z "$repo" ]] || [[ -d "$repo" ]] && echo "Skipping $repo" && continue
        scm-clone "$project" "$repo"
    done
}

function scm-list() {
    # 1) Find compartment OCID by name (under SCM tenancy)
    COMPARTMENT_OCID=$(oci iam compartment list \
        --compartment-id ocid1.tenancy.oc1..aaaaaaaatijo7l7dopcq6ngvl6q3bmlc2p7tsmro6tg5bhzfehkz5im7cuaa \
        --compartment-id-in-subtree true \
        --all \
        --query "data[?name=='ohai_clinical'] | [0].id" \
        --region us-phoenix-1 \
        --profile default \
        --auth security_token)
    echo "Compartment OCID: $COMPARTMENT_OCID"

    # 2) Find DevOps project OCID by name in that compartment
    DEVOPS_PROJECT_ID=$(oci devops project list \
        --compartment-id "$COMPARTMENT_OCID" \
        --all \
        --query "data[?\"name\"=='OHAI_CLINICAL'].id | [0]" \
        --region us-phoenix-1 \
        --profile default \
        --auth security_token)
    echo "DevOps Project OCID: $DEVOPS_PROJECT_ID"

    # 3) List repositories for that project
    oci devops repository list \
        --project-id "$DEVOPS_PROJECT_ID" \
        --all \
        --region us-phoenix-1 \
        --profile default \
        --auth security_token
}


function oc1-refresh() {
    local sleep_value="${1:-1200}"

    while oci session refresh --profile oc1; do 
        sleep "$sleep_value"; 
    done
}
