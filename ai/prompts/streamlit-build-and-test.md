Build a Python data app of the Streamlit framework with the test app of its step pack in a sites folder and prove it with its first webship-js feature.

The launch command below is for Claude Code, the default; the text between the triple quotes can be given to another AI CLI as it is.

```
claude --permission-mode bypassPermissions """
Build the Streamlit app named <name> with the framework's release <1.68.0|X.Y.Z> with the test app in this sites folder and test it with webship-js
# ~/workspace/<dev|test|sandboxes|demos> · https://<name>.ddev.site · container-based (DDEV by default)
# the builder deletes a project of the same name first: stop if <name> is an app somebody still needs
# a project of type generic (the web container capped at 1 GB): check free -g and df -h / first, build one app at a time
# nothing on the host: the app brings its own Python into its container (uv, in the project folder); only the open-source framework, no hosted service, no account anywhere
# a feature to write or a run to read: the book Automated Functional Testing Recipes first (its README.md, then the matching chapter), from .claude/automated-functional-testing-recipes/ in the project, ~/.claude/automated-functional-testing-recipes/ or https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes

1. bash cmd-streamlit-project.sh <name> --streamlit-version <1.68.0|X.Y.Z> --install
   (the test app of the step pack, the framework at the release, its own Python, running)
2. bash cmd-tools-streamlit-cli.sh <name>
   tell me the release, the Python, the address and whether it answers
3. bash cmd-tools-testing.sh <name>
   webship-js, the step pack, the address and tests/features/site.feature
4. bash cmd-tools-testing.sh <name> --dry-run --path tests/features/site.feature
5. bash cmd-tools-testing.sh <name> --run --path tests/features/site.feature

If a command fails, show the line that failed and stop. Do not retry with other flags.
When the feature is green: the address, the release, how many scenarios and steps passed.
Then ask me whether to keep the app or remove it with: bash cmd-tools-remove.sh <name>
"""
```
