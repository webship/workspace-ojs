#!/usr/bin/env bash

# Installed by the Open Journal Systems plugin (plugins.sh --install ojs); __WORKSPACE__ is the workspace it was
# installed into.
#
# The system's own command-line tools and the run of one journal site of this workspace, in its containers: say what
# the site is, run a tool of its tools/ folder, run the jobs of its queue, show its log, say what the test journal
# holds, remove what a stopped test run left, add or cancel the default accounts. Nothing here runs on the host.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="ojs";

ARGPARSE_DESCRIPTION="Run the system's own tools for a journal site of __WORKSPACE__: status, a tool, the job queue, its log, what it holds, a tidy-up, the default accounts"
# The args file comes with the plugin: core/scripts/plugins/ojs/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/ojs/args/arg-ojs-cli.sh || exit 1 ;

shift $#;

ojs_cli_tool ;
