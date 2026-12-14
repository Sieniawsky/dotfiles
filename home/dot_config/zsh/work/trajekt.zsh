# Trajekt. Everything work-specific for Trajekt lives in this file.

export TRAJEKT_HOME="$HOME/trajekt"
export TRAJEKT_OPS_RO_PROFILE=trajekt-web-infra   # read-only tier (status/logs/diff)
export WORKER_SECRET_PROFILE=trajekt-web-infra    # secret verify/get/set (already the default)

# Projects: each is a cd alias and a `dev` target (`proj` is in aliases.zsh).
proj traj   ~/trajekt
proj web    ~/trajekt/TrajektWeb
proj vision ~/trajekt/TrajektVision
proj infra  ~/trajekt/TrajektInfrastructure
proj tds    ~/trajekt/TrajektDataScience
proj core   ~/trajekt/TrajektCore
proj arc    ~/trajekt/ArcMachine
proj bull   ~/trajekt/bullpen
proj cont   ~/trajekt/TrajektContracts
alias arcup='source ./arc-py3.12/bin/activate && source ./mocks.env && sudo ./start_mock.bash MartinSandbox'

# Team shell helpers, once TrajektWeb is cloned on this machine.
[[ -r "$TRAJEKT_HOME/TrajektWeb/scripts/trajekt.zsh" ]] && source "$TRAJEKT_HOME/TrajektWeb/scripts/trajekt.zsh"

# AsyncAPI CLI completions, if the CLI has been run once.
ASYNCAPI_AC_ZSH_SETUP_PATH="$HOME/Library/Caches/@asyncapi/cli/autocomplete/zsh_setup"
[[ -r "$ASYNCAPI_AC_ZSH_SETUP_PATH" ]] && source "$ASYNCAPI_AC_ZSH_SETUP_PATH"
