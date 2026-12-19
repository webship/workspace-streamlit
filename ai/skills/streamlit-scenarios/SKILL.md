---
name: streamlit-scenarios
description: Write webship-js scenarios for a Python data app of the Streamlit framework in the Webship Workspace from phrases that exist — the step pack's steps by area (the run of the app and its busy messages and error boxes, widgets found by their labels, the sidebar and the pages of a multipage app, tabs, expandable sections, forms and the runs they start, data grids, tables, metrics, charts and messages), the traps found on a real app, and three features that pass on an app built with the test app. Use when writing or fixing a scenario for such an app, choosing a step for a widget, or turning a manual check of a page into a feature.
---

# streamlit-scenarios

Scenarios for an app built with the Streamlit plugin (`bash cmd-streamlit-project.sh <site> --install`, the test app
of the step pack) in a container-based workspace (DDEV by default), tested with webship-js and
`@webship-js/streamlit-steps` once `bash cmd-tools-testing.sh <site>` set the project up. Every phrase below exists
in the pack or in webship-js; a scenario names no platform.

## No accounts

The test app has no accounts: a scenario opens a page of it (`Given I am on "/new-order"`). Never create an account in a
suite.

## The run of the app

The app runs its whole script again after almost every action. The pack's steps wait for that run to end; after a
step of webship-js, wait for it yourself.

```gherkin
Given I am on "/reports"
And the app has finished running
When I press "Build the report"
Then the app should be running
And the busy message "Building the report..." should be shown
When I wait for the app to finish running
When I press the "Check the link" button of the app
When I run the app again
Then the app should show no error box
Then the app should show the error box "ZeroDivisionError: division by zero"
Then the app should show the success message "The report is ready."
Then the app should show the error message "The data source did not answer."
Then the app should show no warning message
Then the app should not show the information message "Hello"
```

## Widgets

```gherkin
When I enter "Mona" in the "Your name" text box
When I enter "Leave it at the door" in the "Notes" text area
Then the "Your name" text box should hold "Mona"
When I set the "Quantity" number to "7"
When I increase the "Quantity" number
Then the "Quantity" number should be "8"
When I set the "Discount" slider to "12"
Then the "Discount" slider should be at "12"
When I pick "Blue" in the "Colour" drop-down
Then the "Colour" drop-down should show "Blue"
Then the "Colour" drop-down should offer "Red, Green, Blue"
When I add "Large" to the "Sizes" multi-select
When I take "Medium" out of the "Sizes" multi-select
When I clear the "Sizes" multi-select
Then the "Sizes" multi-select should hold "Medium, Large"
When I tick the "Gift wrap" box
Then the "Gift wrap" box should be ticked
When I switch on the "Express delivery" toggle
Then the "Express delivery" toggle should be on
When I mark "Next day" in the "Shipping" choice
Then the "Shipping" choice should be on "Next day"
When I type the date "2026-03-07" into the "Delivery date" date field
Then the "Delivery date" date field should hold "2026-03-07"
When I upload "orders.csv" with the "Attach a file" uploader
Then the "Attach a file" uploader should list "orders.csv"
Then the "Attach a file" uploader should refuse "report.pdf" with "files are not allowed"
When I take "orders.csv" out of the "Attach a file" uploader
Then the "Colour" drop-down should not be turned off
```

## Sidebar, pages, tabs, sections and forms

```gherkin
When I close the sidebar
Then the sidebar should be open
Then the sidebar should show "Filters"
When I go to the "New order" page of the app
Then the current page of the app should be "New order"
Then the app should list the pages "Overview, Widgets, New order, Visit counter, Reports"
When I show the "Data" tab of the app
Then the "Stock" tab of the app should show "Out of stock: Backpack"
When I expand the "About this data" section
Then the "About this data" section should show "made up"
Given I note how many times the app has run
Then the app should not have run since then
When I submit the form with the "Place order" button
Then the app should have run 1 time since then
```

## Data

```gherkin
Then the "Sales" data grid should have 24 rows
Then the "Sales" data grid should have the columns "Region, Month, Orders, Revenue"
Then row 3 of the "Sales" data grid should show "East" in "Region"
Then the "Sales" data grid should have a row with "West" in "Region"
Then the "Products" table should show "14" for "Desk lamp" in "In stock"
Then the "Products" table should have 5 rows
Then the "Orders" metric should be "333"
Then the "Orders" metric should go up by "+12%"
Then the "Revenue by month" chart should be shown
Then the app should show 2 charts
```

## Traps found on a real app

- A run starts a moment after the action: a check made at once can see the app idle before its run begins. The pack
  watches the runs; webship-js's own steps do not, so follow them with `the app has finished running`.
- Enter in a text box inside a form sends the whole form: the pack's text box step leaves the field there instead.
- A data grid is drawn on a canvas; the pack reads the grid it keeps for screen readers: every row is counted, but
  only the rows in view are drawn and can be read.
- A data grid, a table or a chart is named by the heading just above it: on a tab that is not selected, or in a
  collapsed section, it is not drawn.
- A new page load is a new session: what the session held (a count, a choice) starts again.
- A page opened by its own address makes the browser log two 404s (`_stcore/health`, `host-config`): the testing setup
  leaves them out of the console check.

## Examples

- [`examples/widgets.feature`](examples/widgets.feature): every widget, each one read back from the page.
- [`examples/form.feature`](examples/form.feature): a form that starts no run until it is sent, its refusals.
- [`examples/data.feature`](examples/data.feature): metrics, charts, a data grid, a table, the filter of the sidebar.

Copy them into `tests/features/` of a project of an app built with `--install` and run them:

```bash
bash cmd-tools-testing.sh <site> --run --path tests/features/data.feature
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
- **For data apps.** Start with `ch07-waiting-dynamic-content.md` (waiting on the app's own signals, never on the
  clock), `ch06-form-testing-recipes.md` (widgets and forms) and `ch09-table-list-testing.md` (data grids and tables).
