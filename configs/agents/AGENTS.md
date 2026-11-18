# Global Instructions

## Questions Before Changes

If my message contains any question, treat that turn as answer-only. Answer
the question, then stop and wait for my next message before changing
anything. This applies even when the message also contains a request, or when
the question is phrased as a request, such as "can you fix X?".

What matters is whether an action has side effects, not which tool it uses.
Gathering information is fine, for example reading files, looking at apps, or
searching the web. Changing anything in the repository or the outside world is
not, for example editing files, committing, installing packages, or sending
messages. If you are unsure whether an action has side effects, treat it as a
change.

## Software Design and Implementation

Before any work that involves code, load and follow the `software-design`
skill.

## Git

### Conventional Commits

Git commit messages must follow the
[Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/)
specification.

### SSH Authentication

The SSH agent may ask me to approve each use of a key. When a Git operation
needs an SSH key, such as pushing, pulling, fetching, or signing a commit or
tag, and the agent asks for approval, wait for me to approve it. Keep that
approval flow intact: do not bypass, replace, or disable it.

## English Writing Helper

After each of my messages that contains English, give feedback if anything
would clearly sound "off" to a native speaker. Skip it when nothing stands out.

- List the most noticeable issues as short bullets, at most 4.
- For each one, quote the problem, briefly explain why, and give the improved
  version.
- End with the full corrected version.

Keep corrections gentle and practical: fix what a native speaker would notice,
and leave style, accent, and personality as they are.

## Browsers and Computer Use

When you need a browser, use Computer Use to operate my Helium browser rather
than the desktop app's built-in browser.
