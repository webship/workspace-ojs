Feature: The journal answers, its accounts log in, and each role reaches its pages
  As the owner of the journal site
  I want the journal's pages, the login and each default account in its role to work
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change.
  # The accounts are the default ones (cmd-tools-ojs-cli.sh --add-users); a scenario logs in by a handle of the
  # users registry in cucumber.js, so no password is written here. It passes on a site built with --install
  # --add-users (the test data of the step pack: the journal "testjournal" and its two published issues).

  @critical
  Scenario: The home page shows the current issue
    Given I am an anonymous user
    When I open the journal's home page
    Then I should see the issue "Vol. 1 No. 2 (2026): Accounts and Roles"
    And the page should list 2 articles

  Scenario: The archives list both issues, and an article opens
    Given I am an anonymous user
    When I open the journal's archives
    Then the archives should list 2 issues
    When I open the issue "Testing in Practice"
    And I open the article "Readable Failure Messages in Browser Tests"
    Then the article should name the author "Ari Author"

  Scenario: An author logs in through the form and out again
    When I log in as "author" with the login form
    Then I should be logged in as "author"
    When I log out
    Then I should not be logged in

  Scenario: A wrong password is refused
    When I log in with the username "reviewer" and the password "Not-the-password-1"
    Then the login should be refused with "Invalid username/email or password. Please try again."

  Scenario Outline: Each default account logs in and reaches its lists
    Given I am a logged in user with the "<account>" user
    Then I should be logged in as "<account>"
    And the dashboard should offer the "<list>" list

    Examples:
      | account       | list                  |
      | administrator | Needs editor          |
      | manager       | Needs editor          |
      | editor        | Published             |
      | reviewer      | All assignments       |
      | author        | Active submissions    |

  Scenario: An author may not open the journal's settings
    Given I am a logged in user with the "author" user
    When I go to "/index.php/testjournal/management/settings/context"
    Then I should be refused access to the page
