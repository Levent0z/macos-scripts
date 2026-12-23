alias gb='git branch --show-current'
alias gs='git status'
alias grv='git remote -v'
alias gbv='git branch -v'
alias gbv='git branch -vr'
alias nogpg='git config commit.gpgsign false'
alias pdgithub='pushd ~/github'

## Git list branch names in origin or upstream
alias glbo='git ls-remote --heads origin | cut -d / -f 3'
alias glbu='git ls-remote --heads upstream | cut -d / -f 3'

## Use "gh prs" to show open PRs using GitHub CLI
which gh >/dev/null && ! (gh alias list | grep -E '^prs:' >/dev/null) && gh alias set prs "api -X GET search/issues  -f q='is:open, author:$(whoami), is:pr' --jq '.items[].html_url'" >/dev/null

function gl() {
    local LINES=10
    [[ -z $1 ]] || LINES=$1
    git log --pretty=format:"%h%x09%an%x09%ad%x09%s" --date=iso -n$LINES
}
## oh-my-zsh github plugin defines gl, so we need to unalias it first if it is defined
unalias gl 2>/dev/null


function glo() {
    local LINES=10
    [[ -z $1 ]] || LINES=$1
    git log --oneline -n$LINES
}

## Git Fetch Upstream
function gfu() {
    git checkout master && git fetch upstream && git rebase upstream/master
}

## Git Fetch Origin
function gfo() {
    git checkout master && git fetch origin && git rebase origin/master
}

## Git Fetch Origin (develop)
function gfod() {
    git checkout develop && git fetch origin && git rebase origin/develop
}

## Git Fetch Origin (main)
function gfom() {
    git checkout main && git fetch origin && git rebase origin/main
}

## Git Fetch Origin (release/current)
function gforc() {
    git checkout release/current && git fetch origin && git rebase origin/release/current
}

## Git rebase Origin/develop
function grod() {
    git rebase origin/develop
}

## Git add workspace for existing branch
function gaw() {
    if [ -z "$1" ]; then
        echo "Please provide existing branch name (don't specify origin)"
        return 1
    fi
    local LOCALDIR
    LOCALDIR=$(basename "$PWD")
    local TARGET="../${LOCALDIR}__$1"
        
    git worktree add "$TARGET" "origin/$1" && cd "$TARGET" || return 1
}

## Git add workspace for new branch
function gnaw() {
    if [ -z "$1" ]; then
        echo 'Please provide new branch name, which will also be the name of the folder'
        return 1
    fi
        
    git worktree add -b "$1" "../$1" && cd "../$1" || return 1
}



## git remove workspace folder
function grw() {
    if [ -z "$1" ]; then
        echo "Please provide name of worktree folder to remove. Assumes it's a sibling to the current original folder"
        return 1
    fi
    git worktree remove "../$1"
}

## Git Remote Add
function gra() {
    # Git remote add upstream, assuming fetch and push URLs are the same for "origin"
    if [ -z "$1" ]; then
        echo 'Please provide the upstream repo org name'
        return 1
    fi

    local ORIGIN=$(git remote -v | grep -e "^origin" | head -1 | cut -c 8- | cut -d' ' -f1)
    local LEFT=$(echo $ORIGIN | cut -d':' -f1)
    local RIGHT=$(echo $ORIGIN | cut -d'/' -f2)
    local UPSTREAM="$LEFT:$1/$RIGHT"
    git remote add upstream $UPSTREAM
    git remote -v | grep -e "^upstream"
}

# Returns 1 if git branch has changes
function gd() {
    if [[ $(git status 2>/dev/null | tail -n1) != *"working tree clean"* ]]; then
        return 1
    else
        return 0
    fi
}

function parse_git_dirty() {
    [[ $(git status 2>/dev/null | tail -n1) != *"working tree clean"* ]] && echo "*"
}

function parse_git_branch() {
    git branch --no-color 2>/dev/null | sed -e '/^[^*]/d' -e "s/* \(.*\)/\1/"
}

function parse_git_branch_dirty() {
    git branch --no-color 2>/dev/null | sed -e '/^[^*]/d' -e "s/* \(.*\)/\1$(parse_git_dirty)/"
}

function git_branch_text() {
    #outputs a text to use in export PS1 statement
    local gb=$(parse_git_branch)
    [[ -n "$gb" ]] && echo "$gb$(parse_git_dirty)"
}

# Use a specific SSH file when pushing to git
function gitSsh() {
    if [ -z $1 ]; then
        echo "Please specify the name of the private SSH file under $HOME/.ssh"
        return 1
    fi
    export GIT_SSH_COMMAND="ssh -i $HOME/.ssh/$1"
}

function gitWho() {
    echo "user.name: $(git config --get user.name)"
    echo "user.email: $(git config --get user.email)"
    echo "GIT_SSH_COMMAND=$GIT_SSH_COMMAND"
    [[ -z "$GIT_SSH_COMMAND" ]] && echo 'Use "gitSsh filename" to set GIT_SSH_COMMAND env variable'
    return 0
}

function gitPoke() {
    # Use this function to push an empty commit to retrigger CI
    if [[ $(git status -s) == '' ]]; then
        git commit -m "chore: retrigger checks" --allow-empty && git push
    else
        echo 'You have uncommitted changes'
        return 1
    fi
}

function gitNoPager() {
    # Prevents git log and git branch from opening theit outputs in less
    git config --global pager.branch false
    git config --global pager.log false
}

function gitTheirs() {
    local CONFLICTING=$(git diff --name-only --diff-filter=U)
    echo "$CONFLICTING"
    echo -n 'This will "accept theirs" and git add the above files. Are you sure? (y/N) '
    read RESP
    [[ "$RESP" != 'y' ]] && [[ "$RESP" != 'Y' ]] && echo 'Nothing done.' && return
    echo "$CONFLICTING" | xargs git checkout --theirs
    echo "$CONFLICTING" | xargs git add
    echo -n 'Continue with rebase? (Y/n) '
    read RESP
    [[ "$RESP" == 'n' ]] || [[ "$RESP" == 'N' ]] && echo 'Skipped.' && return
    git rebase --continue
}

function gitPr() {
    if [ -z "$1" ]; then
        echo 'Please specify the PR number'
        return 1
    fi
    git fetch upstream "pull/$1/head:PR$1" && git checkout PR$1
}

function gitHistory() {
    # Hack
    local MY_PATH="$HOME/github/levent0z/macos-scripts"
    "$MY_PATH/git_history.sh" "$1"
}

function gcb() {
    [[ -z $1 ]] && echo 'Please specify a suffix to the branch' && return 1
    git checkout -b $(date "+%y%m%d")-$1
}

function gpo() {
    git push -u origin $(git branch | grep '*' | cut -d ' ' -f2)
}

function gro() {
    echo -n 'This will git restore all files in the current status (including untracked files). Are you sure? (y/N) '
    read RESP
    [[ "$RESP" != 'y' ]] && [[ "$RESP" != 'Y' ]] && echo 'Nothing done.' && return
    git status --porcelain | awk -F' ' '{ print $2 }' | xargs git restore
}

function tags26() {
    git tag --merged HEAD --list '26.[0-9][0-9].*' --sort=-version:refname | head -n 1
}

function listMissingInRc() {
    # Lists missing commits in release/current that are in master in chronologically descending order
    
    local AUTHOR="$1"
    if [ -z "$AUTHOR" ]; then
        AUTHOR='levent.oz@oracle.com'
    fi

    git log --right-only --cherry-pick origin/release/current...origin/master \
        --format='| %h | %cI | %ae | %s |' \
        --author="$AUTHOR"
}

function listMissingInLocal() {
    # Lists missing commits in current branch that are in master in chronologically descending order
    
    local AUTHOR="$1"
    if [ -z "$AUTHOR" ]; then
        AUTHOR='levent.oz@oracle.com'
    fi

    git log --right-only --cherry-pick HEAD...origin/master \
        --format='| %h | %cI | %ae | %s |' \
        --author="$AUTHOR"
}



function cherryPickMasterIntoInRc() {
    # Cherry-picks the missing commits in release/current that are in master in the correct commit order

    local AUTHOR="$1"
    if [ -z "$AUTHOR" ]; then
        AUTHOR='levent.oz@oracle.com'
    fi

    local CURRENT_BRANCH
    CURRENT_BRANCH="$(git branch --show-current)"
    if [[ "$CURRENT_BRANCH" == 'master' || "$CURRENT_BRANCH" == 'release/current' ]]; then
        echo "Error: cherry-picking must be run from a local branch, not $CURRENT_BRANCH." >&2
        return 1
    fi

    echo -n '⚠️ Confirm you are on a LOCAL branch off of release/current and have recently rebased to origin/release/current. Continue? (y/N) '
    read -r RESP </dev/tty
    [[ "$RESP" != 'y' && "$RESP" != 'Y' ]] && echo 'Nothing done.' && return 1

    local SHA
    while IFS= read -r SHA; do
        echo -n "Cherry-pick $SHA? (Y/n) "
        read -r RESP </dev/tty
        [[ "$RESP" == 'n' || "$RESP" == 'N' ]] && continue

        local HEAD_BEFORE
        HEAD_BEFORE="$(git rev-parse HEAD)"
        git cherry-pick --allow-empty --empty=drop "$SHA" || return 1
        [[ "$(git rev-parse HEAD)" == "$HEAD_BEFORE" ]] && echo "Dropped $SHA (changes already present)."
    done < <(git log --right-only --cherry-pick --reverse origin/release/current...origin/master \
        --format='%H' \
        --author="$AUTHOR")
}

function cherryPickMasterIntoLocal() {
    # Compare against HEAD so reruns skip patches already cherry-picked onto this branch.
    # Resolve conflicts with git cherry-pick --continue (or --skip), then rerun this function.
    local AUTHOR="${1:-levent.oz@oracle.com}"
    local CURRENT_BRANCH
    CURRENT_BRANCH="$(git branch --show-current)" || return 1
    if [[ -z "$CURRENT_BRANCH" || "$CURRENT_BRANCH" == 'master' || "$CURRENT_BRANCH" == 'release/current' ]]; then
        echo 'Error: cherry-picking must be run from a local branch other than master or release/current.' >&2
        return 1
    fi

    if [[ -f "$(git rev-parse --git-path CHERRY_PICK_HEAD)" || -d "$(git rev-parse --git-path sequencer)" ]]; then
        echo 'Finish the current cherry-pick with git cherry-pick --continue, --skip, or --abort, then rerun cherryPickMasterIntoLocal.' >&2
        return 1
    fi

    local COMMITS
    COMMITS="$(git log --right-only --cherry-pick --reverse HEAD...origin/master \
        --format='%H' \
        --author="$AUTHOR")" || return 1
    if [[ -z "$COMMITS" ]]; then
        echo 'No matching commits from origin/master are missing from the current branch.'
        return 0
    fi

    local RESP
    echo -n "Cherry-pick missing commits from origin/master into $CURRENT_BRANCH? (y/N) "
    read -r RESP </dev/tty || return 1
    [[ "$RESP" != 'y' && "$RESP" != 'Y' ]] && echo 'Nothing done.' && return 1

    local SHA HEAD_BEFORE
    while IFS= read -r SHA; do
        echo -n "Cherry-pick $SHA? (Y/n) "
        read -r RESP </dev/tty || return 1
        [[ "$RESP" == 'n' || "$RESP" == 'N' ]] && continue

        HEAD_BEFORE="$(git rev-parse HEAD)" || return 1
        if ! git cherry-pick --allow-empty --empty=drop "$SHA"; then
            echo 'Resolve the cherry-pick, then rerun cherryPickMasterIntoLocal to pick the remaining commits.' >&2
            return 1
        fi
        [[ "$(git rev-parse HEAD)" == "$HEAD_BEFORE" ]] && echo "Dropped $SHA (changes already present)."
    done <<< "$COMMITS"
    return 0
}
