# Reporting Issues and Submitting PRs

Read this when the user wants to report an Cuore bug, suggest a feature, or
contribute a fix upstream.

Cuore lives at https://github.com/CuoreLinux/cuore. Route requests to the right place:

- **Verified bugs** -> GitHub issues.
- **Feature ideas, questions, and "is this a bug?"** -> GitHub Discussions at
  https://github.com/CuoreLinux/cuore/discussions. Start here when the problem isn't clearly a bug in
  Cuore itself.

## Filing a Good Bug Report

The bug template asks for system details (CPU, GPU, Cuore version), a
description with steps to reproduce, and diagnostics. Gather them:

```bash
cuore version

# Generate the diagnostic log (also written to /tmp/cuore-debug.log)
cuore debug --no-sudo --print

# Interactive variant: `cuore debug` can save the log to the current
# directory; the user reads it and attaches it to the issue. Cuore
# never uploads logs itself.
```

**Capture the problem on screen.** A screenshot or short recording of the bug
is often worth more than the description — see [`capture.md`](capture.md) for
`cuore capture screenshot` and `cuore screenrecord`. Keep recordings short
and focused on the misbehavior. GitHub issue attachments are added by
drag-and-drop in the web form, so save the capture and hand the user the file
path to attach (`gh` cannot upload media).

For screen-recording failures specifically, rerun with
`CUORE_SCREENRECORD_DEBUG=true` and attach `$XDG_RUNTIME_DIR/cuore-screenrecord.log` (or `${XDG_STATE_HOME:-$HOME/.local/state}/cuore/cuore-screenrecord.log` without a session runtime directory).

File the issue with `gh` when available:

```bash
gh issue create --repo CuoreLinux/cuore --title "..." --body "..."
```

Include: what happened, what was expected, steps to reproduce, system details,
the attached debug log, and the capture.

## Submitting a PR

Never develop against `/usr/share/cuore`. Clone a working copy instead:

```bash
gh repo fork CuoreLinux/cuore --clone
cd cuore
```

Follow the repository's own `AGENTS.md` for style, testing, and commit
conventions — it is the authority on contributions. Keep commits atomic, run
`./test/all` before pushing, and open the PR with `gh pr create`. A PR that
fixes a visual problem should include before/after captures (again, see
[`capture.md`](capture.md)).
