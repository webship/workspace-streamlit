Feature: The app answers, its pages open, and its widgets, form and data work
  As the owner of the app
  I want its pages, a widget, a form and a data grid to work
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change.
  # The app has no accounts: a scenario opens a page of it. It passes on an app built with --install (the test app
  # of the step pack); for your own pages, change the labels, headings and data.

  @critical
  Scenario: The app answers with its pages and its first page
    Given I am on "/"
    And the app has finished running
    Then the app should list the pages "Overview, Widgets, New order, Visit counter, Reports"
    And the current page of the app should be "Overview"
    And the "Orders" metric should be "333"
    And the app should show no error box

  Scenario: A widget runs the app with its value
    Given I am on "/"
    When I go to the "Widgets" page of the app
    And I pick "Blue" in the "Colour" drop-down
    Then I should see "Colour: Blue"

  Scenario: A form sends its values once
    Given I am on "/new-order"
    And the app has finished running
    When I enter "Acme" in the "Customer" text box
    And I pick "Notebook" in the "Product" drop-down
    And I submit the form with the "Place order" button
    Then the app should show the success message "Order placed: 1 x Notebook for Acme."

  Scenario: The data grid holds the sales
    Given I am on "/"
    When I show the "Data" tab of the app
    Then the "Sales" data grid should have 24 rows
    And row 1 of the "Sales" data grid should show "1200" in "Revenue"
