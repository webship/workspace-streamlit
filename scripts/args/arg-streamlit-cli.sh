#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The Streamlit project in this workspace.')
parser.add_argument('-p', '--pip',
                    default="_none_",
                    help='pip with the app\'s own Python in the web container (uv pip), with its arguments. A value that starts with a dash is joined to the flag with =. Example: --pip "list"')
parser.add_argument('-y', '--python',
                    default="_none_",
                    help='The app\'s own Python in the web container, with its arguments. Example: --python "-c \'import streamlit; print(streamlit.__version__)\'"')
parser.add_argument('-r', '--restart',
                    action='store_true',
                    default=False,
                    help='Start the app again (it reads its code anew).')
parser.add_argument('--logs',
                    action='store_true',
                    default=False,
                    help='Show the end of the web container\'s log.')
parser.add_argument('--files',
                    action='store_true',
                    default=False,
                    help='List the app\'s files (with their checksums) and its health answer, to compare test runs.')
ARGEOF
