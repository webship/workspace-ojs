# @webship.co/workspace-ojs

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-ojs) · [GitHub](https://github.com/webship/workspace-ojs) · [Issues](https://github.com/webship/workspace-ojs/issues) · [Releases](https://github.com/webship/workspace-ojs/releases) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

Open Journal Systems for the [Webship Workspace](https://github.com/webship/workspace) dashboard: a builder that makes
a real journal site, in containers (the official release archive installed with its own command-line installer, and the
test data of the step pack: a made-up journal with its sections and two published issues with their articles), a tool
that runs the system's own tools and its job queue, the default accounts in their roles, the
[journal step pack](https://github.com/webship/ojs-steps) wired into the workspace's testing setup, and its AI items (two
agents, a skill, a command and two prompts), each listed in the workspace folder of its kind.

The workspace is container-based (DDEV by default): a journal site is a row like any other, so the row menus the core
draws (start, stop, launch, clone, remove, tests) work on it unchanged. The plugin claims its sites with a file of its
own (`.ddev/config.ojs.yaml`), so the Tests menu of the row offers the plugin's test users (see
[The default accounts](#the-default-accounts)).

It is made from the reference platform plugin, `@webship.co/workspace-wordpress`, and runs its site the way the
workspace's other PHP plugins do: a project of type php with the system's code in the web container.

## Install

```bash
cd ~/workspace
bash core/scripts/plugins.sh --require @webship.co/workspace-ojs --with-needs   # npm install into the dashboard
bash core/scripts/plugins.sh --activate ojs --with-needs                        # plugins.ojs in settings.yml
bash core/scripts/plugins.sh --install ojs                                      # commands, functions, args, AI items
bash core/scripts/plugins.sh --configure ojs                                    # nothing to configure: it has no settings file
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require ojs --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The same four steps are buttons on the dashboard's **Settings → Plugins** page. `--install` is idempotent.
`--uninstall` removes what it placed; an AI item you edited stays. `--remove ojs` then takes the package out of
the dashboard.

Everything the plugin carries lands in the folder it belongs to, when that folder is an active workspace folder:

| What | Lands in |
| --- | --- |
| `cmd-ojs-project.sh`, `cmd-tools-ojs-cli.sh` | every active sites folder: `dev/`, `test/`, `sandboxes/`, `demos/` |
| The agents `ojs-site-builder`, `ojs-tester` | `ai-agents/` |
| The skill `ojs-scenarios` | `ai-skills/` |
| The command `/ojs-test` | `ai-commands/` |
| The prompts `ojs-build-and-test`, `ojs-scenarios-for-an-area` | `ai-prompts/` |

There they are listed like any other item of the folder, and installed into Claude Code from there.

## What it needs

A workspace starts empty, so the manifest says what else this plugin needs (`needs`):

- one sites folder, for the builder and the tool: `dev`, `test`, `sandboxes`, `demos` (`dev` is the one added when none is there). The folder also carries `cmd-tools-testing.sh` and the Users tools this plugin's hooks answer to.
- `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`: the AI folders its agents, its skill, its command and its prompts are placed in.

`--require` says so, `--activate` and `--install` stop until the workspace has them, and `--with-needs` adds what is missing first:

```bash
bash core/scripts/plugins.sh --activate ojs --with-needs   # dev and the four AI folders are required, activated and installed first
bash core/scripts/plugins.sh --install ojs
```

Everything the builder runs for a site runs in containers, through the container tool the workspace already needs:
curl (which fetches the release archive), PHP, npm (which fetches the test data tool from the step pack's package) and
the database are the containers'. The plugin asks for no command of its own on the machine. Its sites run on DDEV, the
workspace's default runtime; the builder does not offer the other runtimes of the workspace yet.

A site is light: a web and a database container, each capped at 1 GB, about 600 MB of memory in use, on the images
the workspace's PHP projects share; the release archive is about 120 MB, the installed site about 400 MB.

## What the package holds

| Path | What it is |
| --- | --- |
| `commands/cmd-ojs-project.sh` | The builder, in the Build list as **Open Journal Systems (a journal, with the test data)**, installed into every sites folder |
| `commands/cmd-tools-ojs-cli.sh` | The system's own tools and the run of a site: what the site is, a tool of its `tools/` folder, its job queue, its log, what it holds, a tidy-up, the default accounts |
| `scripts/functions/fun-ojs.sh` | The bash functions behind both, sourced by bootstrap once installed; the names the core's tools look for (`set_ojs_users`, `add_ojs_users`, `cancel_ojs_users`, `testing_configure_ojs`) |
| `scripts/args/arg-ojs.sh`, `arg-ojs-cli.sh` | Their argparse; the Build form draws the builder's flags from the first |
| `testing/site.feature` | The first feature a site gets when testing is set up |
| `ai/agents/ojs-site-builder.md` | The agent that builds and maintains sites with these commands |
| `ai/agents/ojs-tester.md` | The agent that writes and runs scenarios with the journal step pack |
| `ai/skills/ojs-scenarios/` | The skill: the step pack's phrases by area, the traps found on a real site, three example features |
| `ai/commands/ojs-test.md` | The slash command `/ojs-test <site>`: set up, match every step, run, report |
| `ai/prompts/ojs-build-and-test.md`, `ojs-scenarios-for-an-area.md` | Two prompts: whole launch commands for a new session |
| `src/index.ts` | `register(api)`: what the assistant is told about Open Journal Systems here |
| `features/ojs.feature` | Scenarios for the dashboard's own browser suite |

The test data tool itself (`site/tools/webshipTestSetup.php` of `@webship-js/ojs-steps`) is not copied here: the
builder takes it from the step pack's package at the release line it pins (`^2.0.0`), so the site the workspace builds
is the one the pack's CI proves. `OJS_STEPS_SOURCE=<a package tarball or a checkout of the pack>` takes it from there
instead.

The `workspacePlugin` block in `package.json` is the manifest the installer reads.

## What is different from the reference

DDEV has no project type for this system. The plugin keeps the shape of the reference and changes only this:

| | WordPress (the reference) | Open Journal Systems |
| --- | --- | --- |
| Project | `--project-type=wordpress` | `--project-type=php --docroot=ojs`, PHP 8.3, MariaDB, Apache (the addresses carry the page after `index.php`) |
| Recognised by | The DDEV project type | The file `.ddev/config.ojs.yaml`: the release, whether the test data is in, and the plugin's claim on the project |
| Getting the code | `wp core download` | The official release archive (`ojs-<release>.tar.gz`), unpacked in the web container |
| Install | `wp core install` | `--install`: the system's own command-line installer (`php tools/install.php`, its answers on its input), the address, time zone and mail in `config.inc.php`, then the test data of the step pack (the journal, its sections, two published issues with their articles) and the search index |
| Accounts | WP-CLI | The step pack's test data tool (`php tools/webshipTestSetup.php users`) in the web container, the password in a file only its owner reads (never on a command line) |
| Removing it | `ddev delete` | The same |
| Tests menu of the row | Reads the project type | The plugin's claim: the core offers the plugin's test users (`ojs`) |

No public domain and no account anywhere: the site answers at `https://<name>.ddev.site` through the container tool's
router. Open Journal Systems is under the GPL-3.0 licence.

## Users and roles

The accounts the plugin makes in the test journal, the ones a scenario logs in as.

| User | Role | What they can do |
| --- | --- | --- |
| `administrator` | site administrator, journal manager | Everything, and the site's administration |
| `manager` | journal manager | The journal's settings, users, issues and every submission |
| `editor` | journal editor | The editorial lists, decisions, reviewers, removing a submission |
| `reviewer` | reviewer | The review requests sent to them |
| `author` | author | Their own submissions |

## The commands

Run them from a sites folder. `--help` is safe on both.

### Build a site

```bash
cd ~/workspace/dev
bash cmd-ojs-project.sh ojssite --install --add-users                              # the current release, 3.5.0-7
bash cmd-ojs-project.sh ojssite --ojs-version 3.5.0-7 --install --add-users        # a release of the archive
bash cmd-ojs-project.sh ojsbare                                                    # the release as it comes
```

| Flag | What it does |
| --- | --- |
| `--install` | The system's own installer and the test data of the step pack: the journal "Journal of Webship Testing" (`/index.php/testjournal`), the sections Articles and Reviews, the issues "Vol. 1 No. 1 (2025)" and "Vol. 1 No. 2 (2026)" (current) with two made-up articles each, the search index. Without it the release as it comes, its web installer waiting |
| `--add-users` | With `--install`: the accounts manager, editor, reviewer and author in their roles (without it only administrator signs in) |
| `--ojs-version <3.X.Y-Z>` | The release of the archive, `3.5.0-7` (the current one) by default |
| `--launch` | Open the site when it is ready |

The site answers at `https://ojssite.ddev.site`. A project of the same name is deleted first, with its database.
A build takes about five minutes (the download, then the installer).

`ddev config`, `ddev start` and the delete before a build run one at a time on the machine: the builder and its tool
hold the lock the dashboard and the core's ddev wrapper hold (`.ddev-router.lock` in the workspace folder;
`WORKSPACE_DDEV_LOCK` names another file), so two builds never recreate DDEV's router at once. `lock_wait` in
`core/config/plugin.ojs.settings.yml` (optional) is how many seconds it waits for the lock, 1800 by default.

### Work on a site

```bash
bash cmd-tools-ojs-cli.sh ojssite                                       # release, address, journal, accounts
bash cmd-tools-ojs-cli.sh ojssite --ojs-tool rebuildSearchIndex         # a tool of the system's tools/ folder
bash cmd-tools-ojs-cli.sh ojssite --ojs-tool "upgrade check"            # a tool and its arguments
bash cmd-tools-ojs-cli.sh ojssite --jobs                                # run the jobs waiting in the queue (mail, the index)
bash cmd-tools-ojs-cli.sh ojssite --logs                                # the end of the web container's log
bash cmd-tools-ojs-cli.sh ojssite --counts                              # the accounts, issues and submissions the journal holds
bash cmd-tools-ojs-cli.sh ojssite --tidy                                # remove the submissions a stopped test run left
bash cmd-tools-ojs-cli.sh ojssite --add-users                           # the default accounts again
bash cmd-tools-ojs-cli.sh ojssite --cancel-users                        # disable them (administrator stays)
```

### The default accounts

| Account | Address | Role | Handle in the tests |
| --- | --- | --- | --- |
| `administrator` | `administrator@example.com` | site administrator, journal manager | `administrator` |
| `manager` | `manager@example.com` | journal manager | `manager` |
| `editor` | `editor@example.com` | journal editor | `editor` |
| `reviewer` | `reviewer@example.com` | reviewer | `reviewer` |
| `author` | `author@example.com` | author | `author` |

Each account has the password of the workspace's other default lists and logs in with its user name. They are written
by the step pack's test data tool, run in the web container; the password goes in a file only its owner reads, which is
deleted right after (never on a command line). **Cancel** disables them (the site keeps their past work, and
administrator, the site's own account, stays). They are for local sites and for tests.

The row's Tests menu offers **Add the test users** and **Cancel the test users** for a site this plugin claims: they
run the same list as

```bash
bash cmd-tools-add-users.sh ojssite ojs       # the core's tool, with the plugin's list
bash cmd-tools-cancel-users.sh ojssite ojs
```

A site built without `--install` has not the test data: the tools say so and change nothing.

### Test a site

```bash
bash cmd-tools-testing.sh ojssite                  # webship-js, the step pack, the users registry, a first feature
bash cmd-tools-testing.sh ojssite --run            # run the suite in the container
bash cmd-tools-testing.sh ojssite --run --path tests/features/site.feature
```

`cmd-tools-testing.sh` is the workspace's own. For a journal site it also adds `@webship-js/ojs-steps` to
`package.json`, lists its step definitions in `cucumber.js` after webship-js's own, writes the browser messages the
site's error statuses cause (400, 403, 404, 405, 500), the journal (`journalPath`), the users registry (the handles
above, overridable with `CMS_<HANDLE>_USERNAME`, `_EMAIL` and `_PASSWORD`), the tags that keep the pack's assertions
that must fail out of a normal run, and the site's address in place of the starter's `http://localhost:8080`. It places
`tests/features/site.feature` when the project has none, and makes sure the default accounts are in a site with the
test data. Run it again and it adds what is missing and keeps what you changed.

A scenario of your own reads like this one, from the step pack's phrases (the skill `ojs-scenarios` lists them by
area):

```gherkin
Feature: The journal
  Scenario: A reader finds an article in the archives
    Given I am an anonymous user
    When I open the journal's archives
    And I open the issue "Testing in Practice"
    And I open the article "A Review of Waiting Strategies for Web Pages"
    Then the article should name the author "Ari Author"
```

`tests/features/site.feature` and the features of the step pack pass on a site built with `--install --add-users`.

## The AI items

`ai/` in the package holds one folder per kind, the manifest's `ai` block names each item, and `--install` places
it in the workspace folder of that kind.

| Kind | Item | Use it to |
| --- | --- | --- |
| Agent | `ojs-site-builder` | Build, maintain or remove a site with the commands above, in containers only |
| Agent | `ojs-tester` | Set the testing stack up, look at the pages in the Playwright MCP browser first, write scenarios from the pack's steps and run them; it never creates an account in a suite and never writes a platform name into a step phrase |
| Skill | `ojs-scenarios` | Write a scenario from phrases that exist: the pack's steps by area, the handles of the users registry, the traps found on a real site, and three features that pass on a site with the test data and the default accounts |
| Command | `/ojs-test <site> [feature or @tag]` | Run the suite of a site from inside a session: set up when missing, match every step, run, report what failed and why |
| Prompt | `ojs-build-and-test` | Start a session that builds a site, says what it is, sets the testing stack up and runs the first feature |
| Prompt | `ojs-scenarios-for-an-area` | Start a session that writes and runs the scenarios of one area of a site |

After `--install` each is in its folder on the dashboard. **Install** there puts an agent, a skill or a command
into Claude Code (`~/.claude/agents`, `~/.claude/skills`, `~/.claude/commands`), or from the command line:

```bash
cd ~/workspace/ai-agents   && bash cmd-tools-ai-items.sh ojs-tester --install
cd ~/workspace/ai-skills   && bash cmd-tools-ai-items.sh ojs-scenarios --install
cd ~/workspace/ai-commands && bash cmd-tools-ai-items.sh ojs-test --install
```

A prompt is not installed: it is the whole `claude …` launch command of a new session, and the dashboard's
**New screen** form lists it as a template. By hand, fill the placeholders in and run the command of the file from
the folder it names.

The items are written for any AI CLI, with Claude Code as the default shape: the frontmatter and the file layout
are Claude Code's, the body of each item is plain Markdown that names no tool or feature of one CLI, a command says
in words what its arguments are, and the text between the triple quotes of a prompt can be given to another AI CLI
as it is.

Every step phrase the items show is checked against the definitions of the step pack and of webship-js
(`tests/fixtures/step-definitions.txt`), and every command and flag against the plugin's own.

## Develop it

```bash
npm install     # builds dist/ (TypeScript)
npm run lint
npm test        # the manifest, the commands, the AI items, the functions against a scaffolded project
```

CI runs the same on Node.js 24 and 26, parses every shell script, and runs the plugin's `features/ojs.feature`
against a dashboard with this plugin installed (`webship/workspace/.github/workflows/plugin-browser-suite.yml`).

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic the plugin's menus, pages and settings labels are in Arabic; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.
