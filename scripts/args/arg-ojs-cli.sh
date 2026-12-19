#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The journal site in this workspace.')
parser.add_argument('-t', '--ojs-tool',
                    default="_none_",
                    help='A tool of the system\'s own tools/ folder and its arguments, run in the web container (rebuildSearchIndex, upgrade check, importExport list ...). Example: --ojs-tool "upgrade check"')
parser.add_argument('-j', '--jobs',
                    action='store_true',
                    default=False,
                    help='Run the jobs waiting in the site\'s queue (mail, the search index ...).')
parser.add_argument('--logs',
                    action='store_true',
                    default=False,
                    help='Show the end of the web container\'s log.')
parser.add_argument('--counts',
                    action='store_true',
                    default=False,
                    help='Say what the test journal holds (the accounts, issues, sections, submissions, published articles), to compare test runs.')
parser.add_argument('--tidy',
                    action='store_true',
                    default=False,
                    help='Remove the submissions a stopped test run left behind (those titled "Webship test ...").')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='Make the default accounts administrator, manager, editor, reviewer and author again (their passwords and roles back, enabled).')
parser.add_argument('-x', '--cancel-users',
                    action='store_true',
                    default=False,
                    help='Disable the default accounts (administrator stays: it is the site\'s own).')
ARGEOF
