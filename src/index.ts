/**
 * Streamlit for Webship Workspace: a platform plugin (Python data apps).
 *
 * What the package carries is placed by the installer from the manifest: the builder and the CLI tool in the sites
 * folders, their functions and argparse under core/scripts/plugins/streamlit/ (with the first feature of an app),
 * and its AI items (ai/ in this package) in the folder of their kind: the agents in AI Agents, the skill in AI Skills,
 * the command in AI Commands, the prompts in AI Prompts. The dashboard needs nothing drawn for it: the builder is in
 * the Build list because it is a cmd-*-project.sh, the row menus are the core's, the AI items are listed like any
 * other. What register() adds is what the assistant is told.
 *
 * Everything the dashboard is asked for goes through `api`; this package requires nothing from the dashboard's own
 * files, so it can be installed from npm and removed without a trace.
 */

import type { PluginApi } from '@webship.co/workspace-plugin-api';

/**
 * The plugin's name. A Streamlit app is a DDEV project of type generic: the plugin claims it with
 * .ddev/config.streamlit.yaml, and the core's tools call its functions under streamlit.
 */
export const PLATFORM = 'streamlit';

/** The commands the installer places in every sites folder. */
export const COMMANDS = ['cmd-streamlit-project.sh', 'cmd-tools-streamlit-cli.sh'];

/** The agents the installer places in the AI Agents folder. */
export const AGENTS = ['streamlit-site-builder', 'streamlit-tester'];

/** The skill the installer places in the AI Skills folder (a folder each, with its SKILL.md). */
export const SKILLS = ['streamlit-scenarios'];

/** The slash command the installer places in the AI Commands folder. */
export const AI_COMMANDS = ['streamlit-test'];

/** The prompts the installer places in the AI Prompts folder: each a whole launch command for a new session. */
export const PROMPTS = ['streamlit-build-and-test', 'streamlit-scenarios-for-an-area'];

/** What the assistant is told about Streamlit in this workspace. */
export function assistantContext(): string {
  return [
    'Streamlit (a plugin, @webship.co/workspace-streamlit): a Python data app is built with',
    '`bash cmd-streamlit-project.sh <name> --install` from a sites folder (dev, test, sandboxes, demos):',
    'the framework at a pinned release (1.68.0 by default, with `--streamlit-version`) on its own Python (3.12 by default,',
    '`--python-version`), which uv fetches into the project folder (.uv/, .python/, .venv/), so no image is built;',
    'a DDEV project of type generic (the web container capped at 1 GB) runs the app as a daemon at https://<name>.ddev.site.',
    '`--install` adds the test app of the step pack @webship-js/streamlit-steps (a sales desk with made-up data: Overview,',
    'Widgets, New order, Visit counter and Reports pages); without it the app has a first page to build on.',
    'The app has no accounts: nobody signs in, and --add-users adds nothing.',
    '`bash cmd-tools-streamlit-cli.sh <name>` says what the app is; `--pip <args>` runs pip with its Python, `--python <args>`',
    'runs its Python, `--restart` starts it again, `--logs` shows its log, `--files` lists its files with checksums.',
    '`bash cmd-tools-testing.sh <name>` sets up webship-js with the Streamlit step pack; `--run` runs the suite.',
    `For Streamlit work, hand over to the agents ${AGENTS.map((a) => `\`${a}\``).join(' and ')}.`,
    `The plugin also places the skill ${SKILLS.map((a) => `\`${a}\``).join(', ')} (the step pack's phrases, by area) in ai-skills/,`,
    `the command ${AI_COMMANDS.map((a) => `\`/${a} <site>\``).join(', ')} in ai-commands/ and the prompts ${PROMPTS.map((a) => `\`${a}\``).join(' and ')} in ai-prompts/.`,
    'Only the open-source framework (Apache-2.0): never a hosted service, a paid package or a sign-in to any vendor.',
  ].join(' ');
}

export function register(api: PluginApi): void {
  api.addAssistantContext(assistantContext);
}
