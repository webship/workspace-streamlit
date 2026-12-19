#!/usr/bin/env bash

# Streamlit for the Webship Workspace: make a Python data app in containers (the framework at a pinned
# release, with the app's own Python), add the test app of the step pack (a sales desk with made-up data:
# metrics, charts, a data grid, a table, every widget, a form, session state, a long task), run it, run
# pip and python on it, and wire its step pack into the testing setup.
#
# Placed by `plugins.sh --install streamlit` in core/scripts/plugins/streamlit/functions/, where
# bootstrap sources it after the core's own functions. Everything runs in the project's container (DDEV
# by default), never on the host: the app brings its own language. uv (one binary, put in the project's
# .uv/) fetches a standalone Python into .python/ and installs the app's packages in .venv/, all in the
# project folder, so no image is built and nothing is added to the web image. The web container runs
# the app as a daemon on port 8501; the router sends the project's address to it.
#
# DDEV has no project type for a Python data app, so the project is recognised by a file
# (.ddev/config.streamlit.yaml, written by the builder), and four names are the ones the core's tools
# look for:
#   set_streamlit_users          an empty list: the app has no accounts   (cmd-tools-add-users.sh <project> streamlit)
#   add_streamlit_users          says so, and adds nothing                (the same tool)
#   cancel_streamlit_users       says so, and removes nothing             (cmd-tools-cancel-users.sh <project> streamlit)
#   testing_configure_streamlit  the step pack in the testing stack       (cmd-tools-testing.sh <project>)

# The step pack an app is tested with, the release line it is required at, and where the test app
# comes from: the pack's app/ folder, from npm, or from the tarball or folder STREAMLIT_STEPS_SOURCE
# names.
readonly STREAMLIT_STEPS_PACKAGE='@webship-js/streamlit-steps';
readonly STREAMLIT_STEPS_VERSION='^2.0.0';

# The release of the framework an app is made with (the release the step pack was proven on), and the
# Python uv fetches for it.
readonly STREAMLIT_DEFAULT_RELEASE='1.68.0';
readonly STREAMLIT_DEFAULT_PYTHON='3.12';

# The port the app listens on in the web container.
readonly STREAMLIT_PORT='8501';

# The app has no accounts: nobody signs in. The list is empty, so the core's tools find the plugin's
# list and add or remove nothing.
function set_streamlit_users() {
  users=();
}

# Is this folder an app of this plugin? The builder leaves .ddev/config.streamlit.yaml in it.
function streamlit_is_project() {
  [ -f "${1}/.ddev/config.streamlit.yaml" ] ;
}

# Was the test app of the step pack added (--install)? It brings its Widgets page.
function streamlit_is_installed() {
  [ -f "${1}/app_pages/widgets.py" ] ;
}

# Go to the project a tool was asked about, or say why not.
function streamlit_enter_project() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." ;
    return 1 ;
  fi
  if ! streamlit_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not a Streamlit project (it has no .ddev/config.streamlit.yaml)." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# What the container tool is told about the app: the router sends the project's address to the app on
# port 8501, which the web container runs as a daemon with the project's own Python. The web container
# is capped at 1 GB (the app takes about 150 MB).
function streamlit_write_ddev_config() {
  local project_path="$1" release="$2" python="$3";
  mkdir -p "${project_path}/.ddev" || return 1 ;
  cat > "${project_path}/.ddev/config.streamlit.yaml" <<YAMLEOF
# A Python data app in this project. Written by the Streamlit builder of the workspace; build again
# rather than editing by hand. The web container serves no files of its own: the router sends ports 80
# and 443 of the project's address to the app on port ${STREAMLIT_PORT}, which the web container runs as a
# daemon with the project's own Python (.venv/, made by uv from .uv/ with the Python in .python/).
web_extra_exposed_ports:
  - name: app
    container_port: ${STREAMLIT_PORT}
    http_port: 80
    https_port: 443
web_extra_daemons:
  - name: app
    command: "bash /var/www/html/.ddev/streamlit-serve.sh"
    directory: /var/www/html
web_environment:
  - STREAMLIT_RELEASE=${release}
  - STREAMLIT_PYTHON=${python}
  - UV_PYTHON_INSTALL_DIR=/var/www/html/.python
  - UV_CACHE_DIR=/var/www/html/.uv/cache
YAMLEOF
  cat > "${project_path}/.ddev/docker-compose.streamlit-memory.yaml" <<'YAMLEOF'
# A memory cap, so a build on a shared machine never takes more than its share.
# Written by the Streamlit builder of the workspace.
services:
  web:
    mem_limit: 1g
YAMLEOF
  cat > "${project_path}/.ddev/streamlit-serve.sh" <<SHEOF
#!/usr/bin/env bash
# Runs the app on port ${STREAMLIT_PORT} with the project's own Python. It waits for the install rather
# than fail. Written by the Streamlit builder of the workspace.
cd /var/www/html && [ -x .venv/bin/streamlit ] && [ -f streamlit_app.py ] || { sleep 5; exit 1; }
exec .venv/bin/streamlit run streamlit_app.py --server.port ${STREAMLIT_PORT} --server.address 0.0.0.0 \\
  --server.headless true --browser.gatherUsageStats false
SHEOF
  chmod +x "${project_path}/.ddev/streamlit-serve.sh" ;
  # The project's Python and packages are rebuilt by the builder, never committed.
  cat > "${project_path}/.gitignore" <<'GITEOF'
.venv/
.python/
.uv/
__pycache__/
node_modules/
GITEOF
}

# A command in the web container, with stdin closed: an open stdin pipe keeps some tools waiting for
# input when a builder runs in the background.
function streamlit_exec() {
  ddev exec "$*" < /dev/null ;
}

# The release of the framework in the project.
function streamlit_release() {
  streamlit_exec "cd /var/www/html && .venv/bin/python -c 'import streamlit; print(streamlit.__version__)'" 2>/dev/null | tr -d '\r' ;
}

# Start the app again.
function streamlit_restart() {
  ddev exec "supervisorctl restart webextradaemons:app >/dev/null 2>&1; true" < /dev/null ;
}

# Wait until the app answers its health check on its own port.
function streamlit_wait() {
  local attempt ;
  for attempt in $(seq 1 120) ; do
    if ddev exec "curl -fsS -o /dev/null http://127.0.0.1:${STREAMLIT_PORT}/_stcore/health" < /dev/null > /dev/null 2>&1 ; then
      return 0 ;
    fi
    sleep 2 ;
  done
  echo "The app did not answer; the last lines of the web container:" ;
  ddev logs -s web --tail 40 < /dev/null 2>&1 | tail -40 ;
  return 1 ;
}

# The test app of the step pack (its app/ folder) into .webship-test-app/ of the project: from the
# tarball or folder STREAMLIT_STEPS_SOURCE names, else from npm at the release line of this plugin
# (npm runs in the web container).
function streamlit_fetch_test_app() {
  local project_path="$1" dir="$1/.webship-test-app" ;
  rm -rf "${dir}" && mkdir -p "${dir}" || return 1 ;
  if [ -n "${STREAMLIT_STEPS_SOURCE:-}" ] && [ -d "${STREAMLIT_STEPS_SOURCE}/app" ] ; then
    tar -C "${STREAMLIT_STEPS_SOURCE}/app" --exclude=./.venv --exclude=__pycache__ -cf - . | tar -xf - -C "${dir}" || return 1 ;
  elif [ -n "${STREAMLIT_STEPS_SOURCE:-}" ] && [ -f "${STREAMLIT_STEPS_SOURCE}" ] ; then
    tar -xzf "${STREAMLIT_STEPS_SOURCE}" -C "${dir}" --strip-components=2 package/app || return 1 ;
  else
    ddev exec "cd /tmp && rm -f webship-js-streamlit-steps-*.tgz && npm pack --silent '${STREAMLIT_STEPS_PACKAGE}@${STREAMLIT_STEPS_VERSION}' > /dev/null && tar -xzf webship-js-streamlit-steps-*.tgz -C /var/www/html/.webship-test-app --strip-components=2 package/app && rm -f webship-js-streamlit-steps-*.tgz" < /dev/null || return 1 ;
  fi
  [ -f "${dir}/streamlit_app.py" ] && [ -f "${dir}/app_pages/widgets.py" ] || { echo "The test app of ${STREAMLIT_STEPS_PACKAGE} has no streamlit_app.py or app_pages/." ; return 1 ; } ;
}

# A first page of an app with no pages of the step pack: a title, a button and a message, to build on.
function streamlit_write_starter() {
  local project_path="$1" ;
  rm -rf "${project_path}/app_pages" "${project_path}/data.py" ;
  cat > "${project_path}/streamlit_app.py" <<'PYEOF'
"""The first page of the app, written by the Streamlit builder of the Webship Workspace.

Replace it with the pages of your app.
"""

import streamlit as st

st.set_page_config(page_title="Home")

st.title("Home")
st.write("This app is ready for your pages.")

if st.button("Say hello"):
    st.success("Hello")
PYEOF
}

# Put the app in the project: the test app of the step pack (--install), or its settings with a first
# page of its own; the framework pinned to the release asked for.
function streamlit_add_app() {
  local project_path="$1" release="$2" install="$3" ;
  streamlit_fetch_test_app "${project_path}" || { echo "The test app could not be fetched from ${STREAMLIT_STEPS_PACKAGE}." ; return 1 ; } ;
  cp -a "${project_path}/.webship-test-app/." "${project_path}/" || return 1 ;
  rm -rf "${project_path}/.webship-test-app" ;
  if [ "${install}" != 'yes' ] ; then
    streamlit_write_starter "${project_path}" || return 1 ;
  fi
  printf 'streamlit==%s\n' "${release}" > "${project_path}/requirements.txt" ;
}

# The app's own Python and packages, in the project folder: uv in .uv/, Python in .python/, the
# packages of requirements.txt in .venv/.
function streamlit_install() {
  local python="$1" ;
  echo "Installing the app's Python (${python}) and packages with uv, in the project folder." ;
  streamlit_exec "cd /var/www/html && mkdir -p .uv && { [ -x .uv/uv ] || curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=/var/www/html/.uv UV_NO_MODIFY_PATH=1 sh > /dev/null; }" \
    || { echo "uv could not be fetched." ; return 1 ; } ;
  streamlit_exec "cd /var/www/html && .uv/uv venv --quiet --allow-existing --python ${python} .venv && .uv/uv pip install --quiet --python .venv/bin/python -r requirements.txt" \
    || { echo "The app's packages could not be installed." ; return 1 ; } ;
}

# Build an app from nothing: the container, the app with the framework at a pinned release, with
# --install the test app of the step pack, its Python and packages, and the app running.
function streamlit_build() {
  trim_project_name ;
  local release="${STREAMLIT_VERSION:-${STREAMLIT_DEFAULT_RELEASE}}" ;
  local python="${PYTHON_VERSION:-${STREAMLIT_DEFAULT_PYTHON}}" ;
  if ! [[ "${release}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ; then
    echo "--streamlit-version takes a release of the framework such as ${STREAMLIT_DEFAULT_RELEASE}, not \"${release}\"." ;
    exit 1 ;
  fi
  if ! [[ "${python}" =~ ^3\.[0-9]+$ ]] ; then
    echo "--python-version takes a Python such as ${STREAMLIT_DEFAULT_PYTHON}, not \"${python}\"." ;
    exit 1 ;
  fi
  if ! [[ "${PROJECT_NAME}" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] ; then
    echo "The project name \"${PROJECT_NAME}\" must be small letters, digits and dashes: it is the host name of the app." ;
    exit 1 ;
  fi
  [ "${ADD_USERS}" == 'yes' ] && echo "--add-users: the app has no accounts; nothing is added." ;
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}" ;
  cd "${project_path}" || exit 1 ;

  # A generic web server with no database container: the app answers by itself. Node.js is the
  # workspace's rule for every project (npm fetches the test app, and the testing setup runs on it).
  ddev config --project-type=generic --webserver-type=generic --docroot="" --project-name=${PROJECT_NAME} \
    --omit-containers=db --nodejs-version=$(ddev_nodejs_version) < /dev/null || exit 1 ;
  streamlit_write_ddev_config "${project_path}" "${release}" "${python}" || exit 1 ;
  ddev_up start -y || exit 1 ;

  streamlit_add_app "${project_path}" "${release}" "${INSTALL}" || exit 1 ;
  streamlit_install "${python}" || exit 1 ;
  streamlit_restart ;
  streamlit_wait || exit 1 ;

  if [ "${INSTALL}" == 'yes' ] ; then
    echo "${doc_name} ${PROJECT_NAME} has been built and runs: Streamlit $(streamlit_release), the test app of ${STREAMLIT_STEPS_PACKAGE}." ;
  else
    echo "${doc_name} ${PROJECT_NAME} has been built and runs: Streamlit $(streamlit_release), with a first page (add yours to streamlit_app.py)." ;
  fi
  echo "Go to https://${PROJECT_NAME}.ddev.site" ;

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The app has no accounts: say so, and add nothing.
function add_streamlit_users() {
  echo "The Streamlit app has no accounts: nobody signs in, so there is nothing to add." ;
  return 0 ;
}

# The app has no accounts: say so, and remove nothing.
function cancel_streamlit_users() {
  echo "The Streamlit app has no accounts: nobody signs in, so there is nothing to remove." ;
  return 0 ;
}

# The app's own files (names and checksums, the Python and packages aside) and its health answer: to
# compare test runs.
function streamlit_files() {
  streamlit_exec "cd /var/www/html && find . -path ./.venv -prune -o -path ./.python -prune -o -path ./.uv -prune -o -path ./.ddev -prune -o -path ./node_modules -prune -o -path ./tests -prune -o -name __pycache__ -prune -o -type f -name '*.py' -print -o -type f -name '*.toml' -print -o -type f -name '*.txt' -print | sort | xargs sha1sum; curl -fsS http://127.0.0.1:${STREAMLIT_PORT}/_stcore/health; echo" ;
}

# What cmd-tools-streamlit-cli.sh does: the first of --pip, --python, --restart, --logs, --files that was
# asked for; with none of them, what the app is.
function streamlit_cli_tool() {
  trim_project_name ;
  streamlit_enter_project || exit 1 ;

  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || exit 1 ;
  fi

  if [ ! "${PIP}" == '_none_' ] ; then
    # Unquoted on purpose: --pip "list" is a command and its arguments.
    streamlit_exec "cd /var/www/html && .uv/uv pip ${PIP} --python .venv/bin/python" ;
    exit $? ;
  fi
  if [ ! "${PYTHON}" == '_none_' ] ; then
    streamlit_exec "cd /var/www/html && .venv/bin/python ${PYTHON}" ;
    exit $? ;
  fi

  if [ "${RESTART}" == 'yes' ] ; then
    streamlit_restart ;
    streamlit_wait || exit 1 ;
    echo "Streamlit $(streamlit_release): runs again at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${LOGS}" == 'yes' ] ; then
    ddev logs -s web --tail 100 < /dev/null ;
  elif [ "${FILES}" == 'yes' ] ; then
    streamlit_files || exit 1 ;
  else
    echo "${doc_name}/${PROJECT_NAME}: Streamlit $(streamlit_release) at https://${PROJECT_NAME}.ddev.site" ;
    echo "" ;
    if streamlit_is_installed . ; then echo "Pages: the test app of ${STREAMLIT_STEPS_PACKAGE}" ; else echo "Pages: a first page (add yours to streamlit_app.py)" ; fi
    echo "Python: $(streamlit_exec 'cd /var/www/html && .venv/bin/python --version' 2>/dev/null | tr -d '\r')" ;
    echo "Answering: $(ddev exec "curl -fsS -o /dev/null http://127.0.0.1:${STREAMLIT_PORT}/_stcore/health" < /dev/null > /dev/null 2>&1 && echo 'yes' || echo 'no: start it again with --restart')" ;
  fi
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The step pack in the testing stack of a Streamlit project. The core's testing_configure calls this
# in the project folder once webship-js is scaffolded and before the dependencies are installed; for a
# project that is not one of this plugin it changes nothing.
#
# It adds the pack to package.json, lists its step definitions in cucumber.js after webship-js's own,
# gives cucumber.js the tags that keep the pack's assertions that must fail out of a normal run, an
# empty users registry (the app has no accounts), the one piece of browser console noise that is not the
# app's fault, and the address of the app, and writes a first feature when the project has none of its
# own. Every part is skipped when it is already there, so a second run adds what the first missed and
# never resets a suite.
function testing_configure_streamlit() {
  local project_path="$1";
  streamlit_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  Streamlit: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the Streamlit step pack (${STREAMLIT_STEPS_PACKAGE} ${STREAMLIT_STEPS_VERSION}).";
  local site_name ;
  site_name="$(sed -n 's/^name:[[:space:]]*"\{0,1\}\([A-Za-z0-9._-]*\)"\{0,1\}[[:space:]]*$/\1/p' "${project_path}/.ddev/config.yaml" | head -n 1)" ;

  python3 - "${project_path}" "${STREAMLIT_STEPS_PACKAGE}" "${STREAMLIT_STEPS_VERSION}" "https://${site_name:-${PROJECT_NAME}}.ddev.site" <<'PYEOF' || return 1
import json, os, re, sys

project, pack, version, address = sys.argv[1:5]

# package.json: the pack as a dev dependency, at the release line this plugin was proven on.
pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    open(pkg_file, 'w').write(json.dumps(pkg, indent=2) + '\n')
    print('  package.json: %s %s' % (pack, version))

cucumber_file = project + '/cucumber.js'
src = open(cucumber_file).read()
before = src

if ('node_modules/%s/' % pack) not in src:
    line = "'node_modules/%s/tests/step-definitions/**/*.js'," % pack
    core = re.search(r"^([ \t]*)'node_modules/webship-js/tests/step-definitions/[^']*',.*$", src, re.M)
    opening = re.search(r"^([ \t]*)require:[ \t]*\[[ \t]*$", src, re.M)
    if core:
        src = src[:core.end()] + '\n' + core.group(1) + line + src[core.end():]
    elif opening:
        src = src[:opening.end()] + '\n' + opening.group(1) + '  ' + line + src[opening.end():]
    else:
        sys.exit("  cucumber.js has no require list this can add to. Add this line to it:\n    " + line)
    print('  %s: the step definitions of %s' % (os.path.basename(cucumber_file), pack))

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        block = [
            pad + "// The pack's assertions that must fail are no part of a normal run.",
            pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail',",
        ]
        src = src[:default.end()] + '\n' + '\n'.join(block) + src[default.end():]
        print('  %s: the tags that keep the assertions that must fail out of a normal run' % os.path.basename(cucumber_file))

world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
if not world:
    sys.exit("  cucumber.js has no worldParameters block to add the users registry to.")
if not re.search(r"^[ \t]*users:[ \t]*\{", src, re.M):
    pad = world.group(1) + '  '
    src = src[:world.end()] + '\n' + pad + '// The app has no accounts: nobody signs in.\n' + pad + 'users: {},' + src[world.end():]
    print('  %s: an empty users registry (the app has no accounts)' % os.path.basename(cucumber_file))

# The browser console noise that is not the app's fault: a page opened by its own address (/widgets)
# first asks for /widgets/_stcore/health and host-config, and the browser logs their 404.
noise = "Failed to load resource: the server responded with a status of 404.* @ .*/_stcore/(health|host-config)"
if '_stcore/(health|host-config)' not in src:
    js = re.search(r"^([ \t]*)javascript:[ \t]*\{", src, re.M)
    if js:
        src = src[:js.end()] + " ignore: process.env.WEBSHIP_JS_ERROR_IGNORE || '%s'," % noise + src[js.end():]
        print('  %s: the console noise of a page opened by its own address is left out' % os.path.basename(cucumber_file))
    else:
        world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
        pad = world.group(1) + '  '
        src = src[:world.end()] + '\n' + pad + "javascript: { mode: process.env.WEBSHIP_JS_ERROR_MODE || 'warn', levels: ['error'], ignore: '%s', beforeScenario: false, afterScenario: true }," % noise + src[world.end():]
        print('  %s: the console noise of a page opened by its own address is left out' % os.path.basename(cucumber_file))

# The address the suite opens when LAUNCH_URL is not set: the placeholder of the scaffold becomes the app's.
placeholder = "process.env.LAUNCH_URL || 'http://localhost:8080'"
if placeholder in src:
    src = src.replace(placeholder, "process.env.LAUNCH_URL || '%s'" % address)
    print('  %s: the address of the app (%s)' % (os.path.basename(cucumber_file), address))

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature, when the project has none for the app yet.
  local feature="${WORKSPACE_SCRIPTS}/plugins/streamlit/site.feature" ;
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/site.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/site.feature" \
      && echo "  tests/features/site.feature: a first feature for the pages, a widget, the form and the data grid" ;
  fi
  if ! streamlit_is_installed "${project_path}" ; then
    echo "  the app was built without --install: it has none of the step pack's pages, and site.feature needs them" ;
  fi
}
