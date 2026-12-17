# Command Metadata

Read this before adding or changing commands in `bin/`.

Commands in `bin/` can declare CLI metadata in comments near the top of the
file. `bin/cuore` scans the first 80 lines, and tests expect command metadata
to remain valid.

Supported metadata keys:

- `# cuore:group=...` - override the command group inferred from the filename
- `# cuore:name=...` - override the command name inferred from the filename
- `# cuore:summary=...` - short help text
- `# cuore:args=...` - usage arguments
- `# cuore:examples=...` - examples separated with ` | `
- `# cuore:alias=...` / `# cuore:aliases=...` - alternate routes
- `# cuore:hidden=true` - hide from default command listings
- `# cuore:requires-sudo=true` - mark commands that require sudo

Only use `cuore:examples` where there are args that need explaining.

Prefer explicit metadata for user-facing commands. Keep routes consistent with
the filename unless there is a deliberate alias or compatibility route.

Example:

```bash
# cuore:summary=Take a screenshot
# cuore:args=[smart|region|windows|fullscreen] [slurp|copy]
# cuore:examples=cuore screenshot | cuore capture screenshot region
```
