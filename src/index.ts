/**
 * Open Journal Systems for Webship Workspace: a platform plugin.
 *
 * What the package carries is placed by the installer from the manifest: the builder and the CLI tool in the sites
 * folders, their functions and argparse under core/scripts/plugins/ojs/ (with the first feature of a site), and its
 * AI items (ai/ in this package) in the folder of their kind: the agents in AI Agents, the skill in AI Skills, the
 * command in AI Commands, the prompts in AI Prompts. The dashboard needs nothing drawn for it: the builder is in the
 * Build list because it is a cmd-*-project.sh, the row menus are the core's, the AI items are listed like any other.
 * What register() adds is what the assistant is told.
 *
 * Everything the dashboard is asked for goes through `api`; this package requires nothing from the dashboard's own
 * files, so it can be installed from npm and removed without a trace.
 */

import type { PluginApi } from '@webship.co/workspace-plugin-api';

/**
 * The plugin's name. A journal site is a DDEV project of type php: the plugin claims it with .ddev/config.ojs.yaml,
 * and the core's tools call its functions under ojs.
 */
export const PLATFORM = 'ojs';

/** The commands the installer places in every sites folder. */
export const COMMANDS = ['cmd-ojs-project.sh', 'cmd-tools-ojs-cli.sh'];

/** The agents the installer places in the AI Agents folder. */
export const AGENTS = ['ojs-site-builder', 'ojs-tester'];

/** The skill the installer places in the AI Skills folder (a folder each, with its SKILL.md). */
export const SKILLS = ['ojs-scenarios'];

/** The slash command the installer places in the AI Commands folder. */
export const AI_COMMANDS = ['ojs-test'];

/** The prompts the installer places in the AI Prompts folder: each a whole launch command for a new session. */
export const PROMPTS = ['ojs-build-and-test', 'ojs-scenarios-for-an-area'];

/** What the assistant is told about Open Journal Systems in this workspace. */
export function assistantContext(): string {
  return [
    'Open Journal Systems (a plugin, @webship.co/workspace-ojs): a journal site is built with',
    '`bash cmd-ojs-project.sh <name> --install --add-users` from a sites folder (dev, test, sandboxes, demos):',
    'the official release archive (3.5.0-7 by default, with `--ojs-version`) installed with its own command-line installer,',
    'in a DDEV project of type php served by Apache with the ojs docroot (PHP 8.3, MariaDB, each container capped at 1 GB) at https://<name>.ddev.site.',
    '`--install` adds the test data of the step pack @webship-js/ojs-steps: the journal "Journal of Webship Testing" at /index.php/testjournal,',
    'its sections Articles and Reviews, and two published issues with two made-up articles each (the second is current);',
    '`--add-users` makes the accounts administrator (site administrator), manager (journal manager), editor (journal editor), reviewer and author, each @example.com with the workspace\'s shared password.',
    '`bash cmd-tools-ojs-cli.sh <name>` says what the site is; `--ojs-tool <tool>` runs a tool of its tools/ folder in the web container,',
    '`--jobs` runs its job queue (mail, the search index), `--logs` shows its log,',
    '`--counts` says what the test journal holds, `--tidy` removes the submissions a stopped test run left, `--add-users` and `--cancel-users` manage the default accounts.',
    '`bash cmd-tools-testing.sh <name>` sets up webship-js with the journal step pack; `--run` runs the suite.',
    `For journal work, hand over to the agents ${AGENTS.map((a) => `\`${a}\``).join(' and ')}.`,
    `The plugin also places the skill ${SKILLS.map((a) => `\`${a}\``).join(', ')} (the step pack's phrases, by area) in ai-skills/,`,
    `the command ${AI_COMMANDS.map((a) => `\`/${a} <site>\``).join(', ')} in ai-commands/ and the prompts ${PROMPTS.map((a) => `\`${a}\``).join(' and ')} in ai-prompts/.`,
    'Only the open-source release: never a paid service or a sign-in to any service.',
  ].join(' ');
}

export function register(api: PluginApi): void {
  api.addAssistantContext(assistantContext);
}
