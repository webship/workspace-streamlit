#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the project: its folder, its DDEV project and its host name.')
parser.add_argument('-i', '--install',
                    action='store_true',
                    default=False,
                    help='Add the test app of the step pack: a sales desk with made-up data on five pages (metrics, charts, a data grid, a table, every widget, a form, session state, a long task). Without it the app with a first page, to add your own pages to.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='Accepted for the Build menu: the app has no accounts, so nothing is added.')
parser.add_argument('-v', '--streamlit-version',
                    default="",
                    help='The release of the framework, 1.68.0 (the current one) by default. Example: --streamlit-version 1.68.0')
parser.add_argument('--python-version',
                    default="",
                    help='The Python of the app, which uv fetches into the project: 3.12 by default. Example: --python-version 3.13')
parser.add_argument('-l', '--launch',
                    action='store_true',
                    default=False,
                    help='Open the app in a browser when it is ready.')
ARGEOF
