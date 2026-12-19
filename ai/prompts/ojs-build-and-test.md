Build a journal site of Open Journal Systems with the test data and its default accounts in a sites folder and prove it with its first webship-js feature.

The launch command below is for Claude Code, the default; the text between the triple quotes can be given to another AI CLI as it is.

```
claude --permission-mode bypassPermissions """
Build the journal site named <name> from the release <3.5.0-7|3.X.Y-Z> with the test data and its default accounts in this sites folder and test it with webship-js
# ~/workspace/<dev|test|sandboxes|demos> · https://<name>.ddev.site · container-based (DDEV by default)
# the builder deletes a project of the same name first: stop if <name> is a site somebody still needs
# a project of type php (PHP 8.3, Apache, MariaDB, each container capped at 1 GB, about 600 MB in use, the release archive about 120 MB): check free -g and df -h / first, build one site at a time
# nothing on the host: PHP and the database run in their containers; only the open-source release, no account anywhere
# a feature to write or a run to read: the book Automated Functional Testing Recipes first (its README.md, then the matching chapter), from .claude/automated-functional-testing-recipes/ in the project, ~/.claude/automated-functional-testing-recipes/ or https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes

1. bash cmd-ojs-project.sh <name> --ojs-version <3.5.0-7|3.X.Y-Z> --install --add-users
   (the release, its installer, the test journal with two published issues, the accounts administrator, manager, editor, reviewer and author)
2. bash cmd-tools-ojs-cli.sh <name>
   tell me the release, the address, the journal and the accounts it lists
3. bash cmd-tools-testing.sh <name>
   webship-js, the step pack, the users registry and tests/features/site.feature
4. bash cmd-tools-testing.sh <name> --dry-run --path tests/features/site.feature
5. bash cmd-tools-testing.sh <name> --run --path tests/features/site.feature

If a command fails, show the line that failed and stop. Do not retry with other flags.
When the feature is green: the address, the release, how many scenarios and steps passed.
Then ask me whether to keep the site or remove it with: bash cmd-tools-remove.sh <name>
"""
```
