# Changelog

## 1.0.1 (2026-12-27)

- #3 Take the host network lock around `ddev config` and `ddev start`: the builder and its tool hold the lock the
  dashboard and the core's ddev wrapper hold (`WORKSPACE_DDEV_LOCK` names another file), `lock_wait` in
  `core/config/plugin.ojs.settings.yml` sets how long it waits for it.

## 1.0.0 (2026-12-19)

- First release: the Open Journal Systems builder (`cmd-ojs-project.sh`, the official release archive 3.5.0-7 in a DDEV
  project of type php, installed with its own command-line installer, with the test data of `@webship-js/ojs-steps` and
  the default accounts), the tool for the system's own tools and job queue (`cmd-tools-ojs-cli.sh`), the four user
  functions the core calls, the testing hook that wires the step pack in, and the AI items: the agents
  `ojs-site-builder` and `ojs-tester`, the skill `ojs-scenarios`, the command `/ojs-test` and two prompts.
