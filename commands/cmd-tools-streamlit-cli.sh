#!/usr/bin/env bash

# Installed by the Streamlit plugin (plugins.sh --install streamlit); __WORKSPACE__ is the workspace it was installed into.
#
# The tools of a Streamlit app of this workspace, in its container: what the app is, pip and python with the app's own
# Python, a restart, the log, and the app's files.

# Bootstrap.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

distribution_name="streamlit";

ARGPARSE_DESCRIPTION="The tools of a Streamlit app of __WORKSPACE__: status, pip, python, restart, the log, the app's files"
source ${WORKSPACE_SCRIPTS}/plugins/streamlit/args/arg-streamlit-cli.sh || exit 1 ;

shift $#;

streamlit_cli_tool ;
