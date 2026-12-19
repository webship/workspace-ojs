#!/usr/bin/env bash

# workspace-name: Open Journal Systems (a journal, with the test data)

# Installed by the Open Journal Systems plugin (plugins.sh --install ojs); __WORKSPACE__ is the workspace it was
# installed into.
#
# Build a journal site in containers: the official release archive of Open Journal Systems, in a project of type php
# served by Apache at https://<name>.ddev.site. With --install its own command-line installer and the test data of the
# step pack (a made-up journal with its sections, two published issues with their articles, the search index); with
# --add-users its default accounts administrator, manager, editor, reviewer, author in their roles.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="ojs";
distribution_title="Open Journal Systems";
distribution_webroot="ojs";

ARGPARSE_DESCRIPTION="Build a ${distribution_title} project in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/ojs/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/ojs/args/arg-ojs.sh || exit 1 ;

shift $#;

ojs_build ;
