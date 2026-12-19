#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the project: its folder, its DDEV project and its host name.')
parser.add_argument('-i', '--install',
                    action='store_true',
                    default=False,
                    help='Install the site with its own command-line installer and add the test data of the step pack: a made-up journal (testjournal) with the sections Articles and Reviews, two published issues with two articles each, and the search index. Without it the release as it comes, its web installer waiting.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='With --install, make the default accounts administrator, manager, editor, reviewer and author (each its role in the test journal, @example.com, the workspace\'s shared password). What the test scenarios log in as.')
parser.add_argument('-v', '--ojs-version',
                    default="",
                    help='The release of the official archive, 3.5.0-7 (the current one) by default. Example: --ojs-version 3.5.0-7')
parser.add_argument('-l', '--launch',
                    action='store_true',
                    default=False,
                    help='Open the site in a browser when it is ready.')
ARGEOF
