---
name: ojs-scenarios
description: Write webship-js scenarios for a journal site of Open Journal Systems in the Webship Workspace from phrases that exist — the journal step pack's steps by area (the login form and its refusal, roles and the dashboard's lists, the public journal with its current issue, archives, articles and search, registration refusals, the submission wizard, the editorial workflow with its stages, decisions and reviewers, the reviewer's request and review, the mail catcher), the handles of the users registry, the traps found on a real site, and three features that pass on a site built with the test data and the default accounts. Use when writing or fixing a scenario for a journal site, choosing a step for a page or a workflow, or turning a manual check of a role or a decision into a feature.
---

# ojs-scenarios

Scenarios for a journal site built with the Open Journal Systems plugin (`bash cmd-ojs-project.sh <site> --install
--add-users`, the official release with the test data of the step pack) in a container-based workspace (DDEV by
default), tested with webship-js and `@webship-js/ojs-steps` once `bash cmd-tools-testing.sh <site>` set the project
up. Every phrase below exists in the pack or in webship-js; a scenario names no platform.

## The accounts

Log in by a handle of the users registry in `cucumber.js`: `administrator` (site administrator), `manager` (journal
manager), `editor` (journal editor), `reviewer` and `author`. Never write a password; never create or delete an
account in a suite.

## The session

```gherkin
Given I am a logged in user with the "editor" user
When I log in as "author" with the login form
When I log in with the username "reviewer" and the password "Not-the-password-1"
Then the login should be refused with "Invalid username/email or password. Please try again."
Then I should be logged in as "editor"
Then I should not be logged in
Then I should see the login form
When I log out
```

## Roles and access

```gherkin
Then the dashboard should offer the "Needs editor" list
Then the dashboard should not offer the "Active submissions" list
Then the dashboard should offer the "Published" list with 4 items
When I go to "/index.php/testjournal/management/settings/context"
Then I should be refused access to the page
```

## The public journal

```gherkin
When I open the journal's home page
Then I should see the issue "Vol. 1 No. 2 (2026): Accounts and Roles"
Then the page should list 2 articles
When I open the journal's archives
Then the archives should list the issue "Vol. 1 No. 1 (2025)"
When I open the issue "Testing in Practice"
When I open the article "A Review of Waiting Strategies for Web Pages"
Then the article should name the author "Ari Author"
Then the article should be published in the section "Reviews"
When I search the journal for "waiting"
Then the page should list the article "A Review of Waiting Strategies for Web Pages"
```

## Registration refusals

```gherkin
When I open the journal's registration form
And I fill in the registration form with:
  | Username        | author             |
  | Email           | author@example.com |
  | Password        | One-password-1A    |
  | Repeat password | Another-password-2B |
And I send the registration form
Then the registration should be refused with "The passwords do not match."
Then the registration form should not be sent because "Username" is required
```

## The submission wizard, the workflow and review

```gherkin
Given there is no submission titled "Webship test: A Study"
When I start a new submission titled "Webship test: A Study" in the "Articles" section
When I begin a submission without filling in the form
Then the "Title" field should show the error "This field is required."
When I type "A made-up abstract." in the "Abstract" rich text field
When I continue the submission
Then the submission should be at the "Upload Files" step
When I upload the file "tests/fixtures/manuscript.pdf" as "Article Text"
Then the submission files should list "manuscript.pdf" as "Article Text"
When I submit the submission
Then the submission should be complete
When I open the "Active submissions" list of the dashboard
Then the list should hold the submission "Webship test: A Study"
When I open the submission "Webship test: A Study" from the "Needs editor" list
Then I should be offered the decisions "Send for Review, Accept and Skip Review, Decline Submission"
When I record the decision "Send for Review"
Then the decision should be recorded with "has been sent to the review stage"
Then the submission should be in the "Review" stage
When I assign "Rae Reviewer" as a reviewer
Then the reviewers should list "Rae Reviewer" with "Review Submitted"
When I open the review request for "Webship test: A Study"
When I accept the review request
When I submit the review "Made-up comments." with the recommendation "Accept Submission"
Then the review should be submitted
Then a mail "Invitation to review" should reach "reviewer"
When I remove the submission "Webship test: A Study"
```

## Traps found on a real site

- The dashboard is the editorial side's home: an author lands on their submissions, an editor on "Assigned to me", a
  reviewer on their assignments. The lists load after the page.
- A submission opens in a dialog over the dashboard; a decision is recorded on a page of its own, whose first page
  loads its mail before it may go on (the step waits for it).
- The title and the abstract are rich text editors in frames: type into them with the rich text step, not `I fill in`.
- An upload needs the file in the project: `tests/fixtures/manuscript.pdf` ships in
  `node_modules/@webship-js/ojs-steps/tests/fixtures/`.
- Mail leaves through the site's job queue; the mail step waits for it (`cmd-tools-ojs-cli.sh <site> --jobs` runs the
  queue by hand).
- Remove what a scenario makes as the editor (`I remove the submission`), and start with `there is no submission
  titled`: a stopped run otherwise leaves a submission that changes the dashboard's counts.

## Examples

Three features that pass on a site built with `--install --add-users`: `examples/session.feature`,
`examples/access.feature` and `examples/review.feature`.

Copy them into `tests/features/` of the project and run them (the review example uploads
`tests/fixtures/manuscript.pdf`: copy it from the pack first):

```bash
bash cmd-tools-testing.sh <site> --run --path tests/features/session.feature
```

## The book

For any automated functional testing in this work (a Gherkin feature, a step definition, choosing a
step, a test run and its failures), read the book *Automated Functional Testing Recipes* first.

- **Where.** Use the first that exists: `.claude/automated-functional-testing-recipes/` in the project,
  `~/.claude/automated-functional-testing-recipes/` (installed by webship/webship-js-ai-agent,
  webship/webship-js-skills or webship/ai-agents), or
  https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes
- **How.** Its `README.md` first, then the chapter that matches the task (one file per chapter,
  named by its subject), not the single complete file.
- **Which wins.** The installed webship-js package and the step pack are the source of truth for
  step phrasing. When they differ from the book, follow them and say so.
- **For a journal.** Start with `ch10-authentication-authorization.md` (logins, refusals and what each role may do),
  `ch06-form-testing-recipes.md` (the fields, errors and buttons of a form) and `ch07-waiting-dynamic-content.md`
  (waiting on the site's own signals, never on the clock).
