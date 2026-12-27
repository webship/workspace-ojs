#!/usr/bin/env bash

# Open Journal Systems for the Webship Workspace: build a journal site from the official release archive, installed with
# its own command-line installer, with the test data of the step pack (a made-up journal, its sections, two published
# issues with their articles, and the default accounts in their roles), run its own command-line tools, and wire its
# step pack into the testing setup.
#
# Placed by `plugins.sh --install ojs` in core/scripts/plugins/ojs/functions/, where bootstrap sources it after
# the core's own functions. Everything runs in containers (DDEV by default: `ddev exec php tools/…`), never on the
# host. Only the open-source release: no paid service, no sign-in to any service.
#
# DDEV has no project type for this system, so a site of this plugin is a project of type php that the plugin claims
# with a file of its own (.ddev/config.ojs.yaml, written by the builder: the release and whether the test data is in),
# and four names are the ones the core's tools look for:
#   set_ojs_users          the default accounts                              (cmd-tools-add-users.sh <project> ojs)
#   add_ojs_users          make them in the site, in their roles             (the same tool, and --add-users of the builder)
#   cancel_ojs_users       disable them again                                (cmd-tools-cancel-users.sh <project> ojs)
#   testing_configure_ojs  the step pack in the testing stack                (cmd-tools-testing.sh <project>)

# The step pack a journal site is tested with, and the release line it is required at. The test data tool the builder
# uses ships in that package (its site/ folder): the builder takes it from the release line below, or from the package
# tarball or folder OJS_STEPS_SOURCE names.
readonly OJS_STEPS_PACKAGE='@webship-js/ojs-steps';
readonly OJS_STEPS_VERSION='^2.0.0';

# The release the builder installs when none is asked for, where the system lives in the web container (the docroot
# ojs/, the files folder beside it), and the journal the test data makes.
readonly OJS_DEFAULT_VERSION='3.5.0-7';
readonly OJS_ROOT='/var/www/html';
readonly OJS_JOURNAL='testjournal';

# The default accounts, the ones a scenario logs in as, each with its role in the test journal: administrator (the site
# administrator, and a journal manager), manager (journal manager), editor (journal editor), reviewer, author.
# Accounts are configuration: a test suite never creates or deletes one.
function set_ojs_users() {
  users=(administrator manager editor reviewer author);
  local user ;
  for user in "${users[@]}" ; do
    printf -v "user_${user}_name" '%s' "${user}" ;
    printf -v "user_${user}_mail" '%s' "${user}@example.com" ;
    printf -v "user_${user}_password" '%s' 'dD.123123ddd' ;
  done
  user_administrator_role='site administrator, journal manager';
  user_manager_role='journal manager';
  user_editor_role='journal editor';
  user_reviewer_role='reviewer';
  user_author_role='author';
}

# Is this folder a site of this plugin? The builder leaves .ddev/config.ojs.yaml in it.
function ojs_is_project() {
  [ -f "$1/.ddev/config.ojs.yaml" ] ;
}

# Go to the project a tool was asked about, or say why not.
function ojs_enter_project() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." ;
    return 1 ;
  fi
  if ! ojs_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not a journal site of this plugin (it has no .ddev/config.ojs.yaml)." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# Was the site installed with the test data of the step pack (built with --install)?
function ojs_is_installed() {
  grep -q '^  - OJS_TEST_DATA=true$' "${1:-.}/.ddev/config.ojs.yaml" 2>/dev/null ;
}

# The plugin's claim on the project, and what the web container is told: the release and whether the test data is in.
# Also a memory cap for the web and database containers.
function ojs_write_ddev_config() {
  local project_path="$1" version="$2" install="$3" ;
  cat > "${project_path}/.ddev/config.ojs.yaml" <<YAMLEOF
# The claim of the workspace's Open Journal Systems plugin on this project (a journal site from the official release
# archive). Written by the builder of the workspace; build again rather than editing by hand.
web_environment:
  - OJS_VERSION=${version}
  - OJS_TEST_DATA=${install}
YAMLEOF
  cat > "${project_path}/.ddev/docker-compose.ojs-memory.yaml" <<YAMLEOF
# The memory cap of the containers of this journal site (written by the builder of the workspace).
services:
  web:
    mem_limit: 1g
  db:
    mem_limit: 1g
YAMLEOF
}

# The test data tool of the step pack (site/tools/webshipTestSetup.php), into the system's tools/ folder: from the
# tarball or folder OJS_STEPS_SOURCE names, else from npm at the release line of this plugin (npm runs in the web
# container).
function ojs_fetch_test_tool() {
  local project_path="$1" ;
  local target="${project_path}/ojs/tools/webshipTestSetup.php" ;
  if [ -n "${OJS_STEPS_SOURCE:-}" ] && [ -d "${OJS_STEPS_SOURCE}/site" ] ; then
    cp "${OJS_STEPS_SOURCE}/site/tools/webshipTestSetup.php" "${target}" || return 1 ;
  elif [ -n "${OJS_STEPS_SOURCE:-}" ] && [ -f "${OJS_STEPS_SOURCE}" ] ; then
    tar -xzf "${OJS_STEPS_SOURCE}" -O package/site/tools/webshipTestSetup.php > "${target}" || return 1 ;
  else
    ddev exec "cd /tmp && rm -rf webship-js-ojs-steps-*.tgz && npm pack --silent '${OJS_STEPS_PACKAGE}@${OJS_STEPS_VERSION}' > /dev/null && tar -xzf webship-js-ojs-steps-*.tgz -O package/site/tools/webshipTestSetup.php > ${OJS_ROOT}/ojs/tools/webshipTestSetup.php && rm -f webship-js-ojs-steps-*.tgz" < /dev/null || return 1 ;
  fi
  [ -s "${target}" ] || { echo "The test data tool of ${OJS_STEPS_PACKAGE} was not found." ; return 1 ; } ;
}

# Run the test data tool (setup, users, cancel, counts, tidy) in the web container. The password of the accounts goes in
# a file only its owner reads, which the tool reads and this function deletes: never on a command line.
function ojs_test_tool() {
  local action="$1" password="${2:-}" ;
  if [ -z "${password}" ] ; then
    # The tool's own status, not that of the filter (the container shell stops at a failing command: grep finding nothing).
    ddev exec "cd ojs && php tools/webshipTestSetup.php ${action} > /tmp/webship-test-tool.log 2>&1; s=\$?; grep -v -e '^PHP Deprecated' -e '^Deprecated' /tmp/webship-test-tool.log || true; exit \$s" < /dev/null ;
    return $? ;
  fi
  ( umask 077 ; printf '%s\n' "${password}" > .webship-test-password ) || return 1 ;
  ddev exec "cd ojs && WEBSHIP_TEST_PASSWORD_FILE=../.webship-test-password php tools/webshipTestSetup.php ${action} > /tmp/webship-test-tool.log 2>&1; s=\$?; grep -v -e '^PHP Deprecated' -e '^Deprecated' /tmp/webship-test-tool.log || true; exit \$s" < /dev/null ;
  local status=$? ;
  rm -f .webship-test-password ;
  return ${status} ;
}

# The official release archive, unpacked into the docroot, and the files folder beside it.
function ojs_download() {
  local version="$1" ;
  ddev exec "rm -rf ojs/* && curl -fsSL --retry 3 https://pkp.sfu.ca/ojs/download/ojs-${version}.tar.gz -o /tmp/app.tgz \
    && tar xzf /tmp/app.tgz --strip-components=1 -C ojs && rm /tmp/app.tgz && mkdir -p files" < /dev/null ;
}

# The system's own command-line installer, its answers given on its input (the administrator's password in a file
# only its owner reads), then the address of the site, its host, its time zone and mail to the project's mail catcher
# in config.inc.php.
function ojs_install() {
  local host="$1" password="$2" ;
  ( umask 077 ; printf 'en\n\n%s/files\nadministrator\n%s\n%s\nadministrator@example.com\nmariadb\ndb\ndb\ndb\ndb\n%s\nn\ny\n' \
    "${OJS_ROOT}" "${password}" "${password}" "${host}" > .webship-install-answers ) || return 1 ;
  ddev exec "cd ojs && php tools/install.php < ../.webship-install-answers 2>&1 | grep -v -e Deprecated -e stty | tail -2" < /dev/null ;
  rm -f .webship-install-answers ;
  ddev exec "grep -q '^installed = On' ojs/config.inc.php" < /dev/null || { echo "The installer did not finish." ; return 1 ; } ;
  ddev exec "sed -i \
    -e 's#^base_url = .*#base_url = \"https://${host}\"#' \
    -e 's#^allowed_hosts = .*#allowed_hosts = \"[\\\\\"${host}\\\\\"]\"#' \
    -e 's#^time_zone = .*#time_zone = \"UTC\"#' \
    -e 's#^default = sendmail#default = smtp#' \
    -e 's#^; smtp = On#smtp = On#' \
    -e 's#^; smtp_server = mail.example.com#smtp_server = localhost#' \
    -e 's#^; smtp_port = 25#smtp_port = 1025#' ojs/config.inc.php" < /dev/null ;
}

# The release the site runs.
function ojs_versions() {
  local version ;
  version="$(sed -n 's/^  - OJS_VERSION=//p' .ddev/config.ojs.yaml)" ;
  echo "Open Journal Systems ${version:-(unknown)}" ;
}

# Build a site from nothing: the project and the release; with --install the installer and the test data of the step
# pack (the journal, its sections, two published issues with their articles, the search index), with --add-users the
# default accounts in their roles.
function ojs_build() {
  trim_project_name ;
  local base_url="https://${PROJECT_NAME}.ddev.site" ;
  local version="${OJS_VERSION:-${OJS_DEFAULT_VERSION}}" ;
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;
  local install='false' ;

  if ! [[ "${version}" =~ ^3\.[0-9]+\.[0-9]+-[0-9]+$ ]] ; then
    echo "--ojs-version takes a release such as ${OJS_DEFAULT_VERSION} (the default), not ${version}. Nothing was changed." ;
    exit 1 ;
  fi
  if [ "${ADD_USERS}" == 'yes' ] && [ "${INSTALL}" != 'yes' ] ; then
    echo "--add-users needs --install: the default accounts get their roles in the test journal." ;
    exit 1 ;
  fi
  if [ ${#PROJECT_NAME} -gt 40 ] || ! [[ "${PROJECT_NAME}" =~ ^[a-z0-9][a-z0-9-]*$ ]] ; then
    echo "The project name ${PROJECT_NAME} must be small letters, digits and dashes (its address and its containers take it). Nothing was changed." ;
    exit 1 ;
  fi
  [ "${INSTALL}" == 'yes' ] && install='true' ;

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  # A project of the same name goes first, with its containers and volumes.
  ojs_ddev_locked drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}/ojs" ;
  cd "${project_path}" || exit 1 ;

  # Apache: the system's addresses carry the page after index.php.
  ojs_ddev_locked ddev config --project-type=php --docroot=ojs --project-name=${PROJECT_NAME} --php-version=8.3 \
    --webserver-type=apache-fpm --nodejs-version=$(ddev_nodejs_version) < /dev/null || exit 1 ;
  ojs_write_ddev_config "${project_path}" "${version}" "${install}" || exit 1 ;
  ojs_ddev_locked ddev_up start -y < /dev/null || exit 1 ;

  echo "The official release archive ${version}." ;
  ojs_download "${version}" || { echo "The release ${version} could not be downloaded." ; exit 1 ; } ;

  if [ "${INSTALL}" == 'yes' ] ; then
    set_ojs_users ;
    echo "The system's own command-line installer." ;
    ojs_install "${PROJECT_NAME}.ddev.site" "${user_administrator_password}" || { echo "The installation failed." ; exit 1 ; } ;
    ojs_fetch_test_tool "${project_path}" || { echo "The test data tool could not be fetched from ${OJS_STEPS_PACKAGE}." ; exit 1 ; } ;
    echo "The test data: the journal, its sections, two published issues and their articles." ;
    ojs_test_tool setup "${user_administrator_password}" || { echo "The test data could not be made." ; exit 1 ; } ;
    ddev exec "cd ojs && php tools/rebuildSearchIndex.php > /dev/null 2>&1 && php lib/pkp/tools/jobs.php run > /dev/null 2>&1; true" < /dev/null ;
    if [ "${ADD_USERS}" != 'yes' ] ; then
      ojs_test_tool cancel > /dev/null ;
    fi
  fi

  echo "${doc_name} ${PROJECT_NAME} has been built: $(ojs_versions), at ${base_url}." ;
  if [ "${INSTALL}" == 'yes' ] && [ "${ADD_USERS}" == 'yes' ] ; then
    echo "The journal: ${base_url}/index.php/${OJS_JOURNAL}. The default accounts: administrator, manager, editor, reviewer, author (each @example.com, the workspace's shared password)." ;
  elif [ "${INSTALL}" == 'yes' ] ; then
    echo "The journal: ${base_url}/index.php/${OJS_JOURNAL}. Only administrator signs in; add the other accounts with cmd-tools-ojs-cli.sh ${PROJECT_NAME} --add-users." ;
  else
    echo "The release as it comes (built without --install): its web installer waits at ${base_url}." ;
  fi
  users=() ;

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch "${base_url}" ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# Make the default accounts in the site, in their roles (an account that is there gets its password back and is enabled
# again).
function add_ojs_users() {
  ojs_enter_project || return 1 ;
  if ! ojs_is_installed ; then
    echo "${PROJECT_NAME} has not the test data (it was built without --install): build it again with --install." ;
    cd ${WORKSPACE_ROOT}/${doc_name}; return 1 ;
  fi
  local user user_name user_mail user_role ;
  for user in "${users[@]}" ; do
    user_name="user_${user}_name"; user_mail="user_${user}_mail"; user_role="user_${user}_role";
    echo " ---------------------------------------------------------------- ";
    echo "      User name: ${!user_name}";
    echo "      User mail: ${!user_mail}";
    echo "  User password: the workspace's shared password";
    echo "      User role: ${!user_role}";
    echo " ================================================================= ";
  done
  local status=0 password="user_${users[0]}_password" ;
  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ojs_ddev_locked ddev start -y < /dev/null || status=1 ;
  fi
  ojs_test_tool users "${!password}" || status=1 ;
  cd ${WORKSPACE_ROOT}/${doc_name};
  return ${status} ;
}

# Disable the default accounts (the site keeps their past work; administrator stays: it is the site's own).
function cancel_ojs_users() {
  ojs_enter_project || return 1 ;
  if ! ojs_is_installed ; then
    echo "${PROJECT_NAME} has not the test data (it was built without --install)." ;
    cd ${WORKSPACE_ROOT}/${doc_name}; return 1 ;
  fi
  local user user_name ;
  for user in "${users[@]}" ; do
    user_name="user_${user}_name";
    echo " ---------------------------------------------------------------- ";
    echo "      User name: ${!user_name}";
    echo " ================================================================= ";
  done
  local status=0 ;
  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ojs_ddev_locked ddev start -y < /dev/null || status=1 ;
  fi
  ojs_test_tool cancel || status=1 ;
  cd ${WORKSPACE_ROOT}/${doc_name};
  return ${status} ;
}

# What cmd-tools-ojs-cli.sh does: the first of --ojs-tool, --jobs, --logs, --counts, --tidy, --add-users,
# --cancel-users that was asked for; with none of them, what the site is.
function ojs_cli_tool() {
  trim_project_name ;
  ojs_enter_project || exit 1 ;

  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ojs_ddev_locked ddev start -y < /dev/null || exit 1 ;
  fi

  if [ ! "${OJS_TOOL}" == '_none_' ] ; then
    local tool="${OJS_TOOL%% *}" rest="" ;
    [ "${OJS_TOOL}" != "${tool}" ] && rest="${OJS_TOOL#* }" ;
    if ! [[ "${tool}" =~ ^[A-Za-z][A-Za-z0-9]*$ ]] ; then
      echo "--ojs-tool takes the name of a tool of the system's tools/ folder (rebuildSearchIndex, upgrade, importExport …), not ${tool}." ;
      exit 1 ;
    fi
    ddev exec "cd ojs && php tools/${tool}.php ${rest}" < /dev/null ;
    exit $? ;
  fi

  if [ "${JOBS}" == 'yes' ] ; then
    ddev exec "cd ojs && php lib/pkp/tools/jobs.php run" < /dev/null ;
  elif [ "${LOGS}" == 'yes' ] ; then
    ddev logs -s web --tail 200 < /dev/null ;
  elif [ "${COUNTS}" == 'yes' ] || [ "${TIDY}" == 'yes' ] ; then
    if ojs_is_installed ; then
      ojs_test_tool "$([ "${TIDY}" == 'yes' ] && echo tidy || echo counts)" ;
    else
      echo "${PROJECT_NAME} has not the test data (it was built without --install)." ;
    fi
  elif [ "${ADD_USERS}" == 'yes' ] ; then
    set_ojs_users ;
    add_ojs_users ;
  elif [ "${CANCEL_USERS}" == 'yes' ] ; then
    set_ojs_users ;
    cancel_ojs_users ;
  else
    echo "${doc_name}/${PROJECT_NAME}: $(ojs_versions)" ;
    echo "  the site:            https://${PROJECT_NAME}.ddev.site" ;
    if ojs_is_installed ; then
      echo "  the journal:         https://${PROJECT_NAME}.ddev.site/index.php/${OJS_JOURNAL} (the accounts: administrator, manager, editor, reviewer, author, each @example.com, the workspace's shared password)" ;
    else
      echo "  the release as it comes (built without --install): its web installer, no journal, no accounts" ;
    fi
  fi
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The step pack in the testing stack of a journal site. The core's testing_configure calls this in the project folder
# once webship-js is scaffolded and before the dependencies are installed; for a project that is not one of this
# plugin's it changes nothing.
#
# It adds the pack to package.json, lists its step definitions in cucumber.js after webship-js's own, gives cucumber.js
# the tags that keep the pack's assertions that must fail out of a normal run, the browser messages the site's error
# statuses cause, the journal and the users registry of the default accounts (a handle a scenario reads, mapped to an
# account), and writes a first feature when the project has none of its own. Every part is skipped when it is already
# there, so a second run adds what the first missed and never resets a suite.
function testing_configure_ojs() {
  local project_path="$1";
  ojs_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  Open Journal Systems: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the journal step pack (${OJS_STEPS_PACKAGE} ${OJS_STEPS_VERSION}).";
  set_ojs_users ;
  local registry="" user user_mail user_password ;
  local -A names=([administrator]='Ada Admin' [manager]='Mina Manager' [editor]='Eli Editor' [reviewer]='Rae Reviewer' [author]='Ari Author') ;
  for user in "${users[@]}" ; do
    user_mail="user_${user}_mail"; user_password="user_${user}_password";
    registry="${registry}${user}|${!user_mail}|${!user_password}|${names[${user}]}"$'\n' ;
  done

  local site_name ;
  site_name="$(sed -n 's/^name:[[:space:]]*"\{0,1\}\([A-Za-z0-9._-]*\)"\{0,1\}[[:space:]]*$/\1/p' "${project_path}/.ddev/config.yaml" | head -n 1)" ;

  python3 - "${project_path}" "${OJS_STEPS_PACKAGE}" "${OJS_STEPS_VERSION}" 'CMS' "${registry}" "https://${site_name:-${PROJECT_NAME}}.ddev.site" "${OJS_JOURNAL}" <<'PYEOF' || return 1
import json, re, sys

project, pack, version, prefix, registry, address, journal = sys.argv[1:8]

# package.json: the pack as a dev dependency, at the release line this plugin was proven on.
pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    open(pkg_file, 'w').write(json.dumps(pkg, indent=4) + '\n')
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
    print('  cucumber.js: the step definitions of %s' % pack)

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        block = [
            pad + "// The pack's assertions that must fail are no part of a normal run.",
            pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail',",
        ]
        src = src[:default.end()] + '\n' + '\n'.join(block) + src[default.end():]
        print('  cucumber.js: the tags that keep the assertions that must fail out of a normal run')

world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
if not world:
    sys.exit("  cucumber.js has no worldParameters block to add the users registry to.")
pad = world.group(1) + '  '
additions = []
if not re.search(r"^[ \t]*javascript:", src, re.M):
    additions += [
        pad + "// Left out: the browser logs \"Failed to load resource ... status of N\" for a page that answers with an error",
        pad + "// status (an article that does not exist), and the editorial pages for a request of their own they may not make.",
        pad + "javascript: { mode: process.env.WEBSHIP_JS_ERROR_MODE || 'warn', levels: ['error'], ignore: 'status of (400|403|404|405|500)', beforeScenario: false, afterScenario: true },",
    ]
if not re.search(r"^[ \t]*journalPath:", src, re.M):
    additions += [
        pad + "// The journal of the site the steps work in (its path in the addresses).",
        pad + "journalPath: process.env.JOURNAL_PATH || '%s'," % journal,
    ]
if not re.search(r"^[ \t]*users:[ \t]*\{", src, re.M):
    rows = [r.split('|') for r in registry.splitlines() if r.strip()]
    additions += [
        pad + "// The users registry: a handle a scenario reads, mapped to an account of the site (the default accounts:",
        pad + "// cmd-tools-ojs-cli.sh --add-users). Override one with %s_<HANDLE>_USERNAME, _EMAIL and _PASSWORD." % prefix,
        pad + "users: {",
    ]
    for handle, mail, password, name in rows:
        env = '%s_%s' % (prefix, handle.upper())
        additions.append(pad + "  %s: { username: process.env.%s_USERNAME || '%s', email: process.env.%s_EMAIL || '%s', password: process.env.%s_PASSWORD || '%s', name: '%s' }," % (handle, env, handle, env, mail, env, password, name))
    additions.append(pad + "},")
    print('  cucumber.js: the users registry (%s)' % ', '.join(r[0] for r in rows))
if additions:
    src = src[:world.end()] + '\n' + '\n'.join(additions) + src[world.end():]

# The address the suite opens when LAUNCH_URL is not set: the placeholder of the scaffold becomes the site's.
placeholder = "process.env.LAUNCH_URL || 'http://localhost:8080'"
if placeholder in src:
    src = src.replace(placeholder, "process.env.LAUNCH_URL || '%s'" % address)
    print('  cucumber.js: the address of the site (%s)' % address)

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature, when the project has none for the site yet.
  local feature="${WORKSPACE_SCRIPTS}/plugins/ojs/site.feature" ;
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/site.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/site.feature" \
      && echo "  tests/features/site.feature: a first feature for the journal's pages, the login and the accounts in their roles" ;
  fi

  # The scenarios log in as the default accounts: make sure a site with the test data has them.
  if ojs_is_installed "${project_path}" ; then
    if ( cd "${project_path}" && ojs_test_tool users "${user_administrator_password}" > /dev/null 2>&1 ) ; then
      echo "  the default accounts are in the site (${users[*]})" ;
    else
      echo "  The default accounts could not be made: is the site running (ddev start in ${project_path})?" ;
    fi
  else
    echo "  ${PROJECT_NAME:-the site} has not the test data (built without --install): tests/features/site.feature needs the test journal." ;
  fi
}

# One ddev config, start, restart or delete at a time on this machine: each one can recreate DDEV's shared router,
# and two at once can leave it removed, taking every *.ddev.site address down. The lock is the one the dashboard and
# the core's ddev wrapper hold (WORKSPACE_DDEV_LOCK names another file); a caller that holds it already says so with
# DDEV_ROUTER_LOCK_HELD, and then it is not taken again. The wait for it is plugin_ojs_lock_wait seconds
# (core/config/plugin.ojs.settings.yml, 1800 by default). With no flock on the machine the command runs as before.
function ojs_ddev_locked() {
  local lock="${WORKSPACE_DDEV_LOCK:-${WORKSPACE_ROOT}/.ddev-router.lock}" wait="${plugin_ojs_lock_wait:-1800}" fd rc ;
  [[ "${wait}" =~ ^[0-9]+$ ]] || wait=1800 ;
  if [ -n "${DDEV_ROUTER_LOCK_HELD:-}" ] || ! command -v flock > /dev/null 2>&1 || ! { exec {fd}>> "${lock}" ; } 2> /dev/null ; then
    "$@" ;
    return $? ;
  fi
  if ! flock -x -n "${fd}" ; then
    echo "Waiting for another ddev config or start on this machine to finish (${lock})." ;
    if ! flock -x -w "${wait}" "${fd}" ; then
      exec {fd}>&- ;
      echo "The ddev lock ${lock} was not free after ${wait} s." ;
      return 1 ;
    fi
  fi
  ( exec {fd}>&- ; export DDEV_ROUTER_LOCK_HELD=1 ; "$@" ) ;
  rc=$? ;
  exec {fd}>&- ;
  return ${rc} ;
}
