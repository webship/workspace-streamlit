#!/usr/bin/env bash

# workspace-name: Streamlit (a Python data app, with the test app)

# Installed by the Streamlit plugin (plugins.sh --install streamlit); __WORKSPACE__ is the workspace it was installed into.
#
# Build a Python data app in containers: the framework at a pinned release, with its own Python in the web container
# (uv, in the project folder, fetches a standalone Python and installs the app's packages in .venv), in a generic
# project at https://<name>.ddev.site, the app run as a daemon of the web container. With --install the test app of
# the step pack (a sales desk with made-up data: metrics, charts, a data grid, a table, every widget, a form, session
# state, a long task); without it a first page to build on. The app has no accounts.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="streamlit";
distribution_title="Streamlit";
distribution_webroot="";

ARGPARSE_DESCRIPTION="Build an ${distribution_title} project in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/streamlit/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/streamlit/args/arg-streamlit.sh || exit 1 ;

shift $#;

streamlit_build ;
