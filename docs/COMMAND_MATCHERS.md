# CMD Command Matchers

Rufshift includes a small Clink Lua script with static argument matchers. The goal is to make command names, known subcommands, and known flags easier to distinguish while typing in CMD. These are completion and coloring hints, not full parsers or command validators.

## Current matchers

| Tool | Context added | Reference |
|---|---|---|
| Cargo | Common Cargo subcommands and flags | [Cargo reference](https://doc.rust-lang.org/cargo/commands/index.html) |
| .NET CLI | Common SDK commands and options | [.NET CLI reference](https://learn.microsoft.com/dotnet/core/tools/) |
| CMake | Common command-line options | [CMake command-line manual](https://cmake.org/cmake/help/latest/manual/cmake.1.html) |
| npm / npx | Common package-management commands and flags | [npm CLI documentation](https://docs.npmjs.com/cli/) |
| GitHub CLI (`gh`) | Common top-level command groups and flags | [GitHub CLI manual](https://cli.github.com/manual/) |
| Godot | Common headless/editor/runtime flags | [Godot command line tutorial](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html) |
| Rojo | `init`, `build`, `serve`, `sourcemap`, plugin and related commands | [Rojo repository](https://github.com/rojo-rbx/rojo) |
| Wally | `init`, `install`, `update`, `publish`, package and account commands | [Wally repository](https://github.com/UpliftGames/wally) |
| Lune | `run`, `list`, `build`, and `setup` | [Lune documentation](https://lune-org.github.io/docs/) |

## How coloring works

Clink enables `clink.colorize_input` by default. When enabled, Clink classifies command words and uses its theme settings for command words, executables, aliases, separators, redirections, flags, arguments, and unrecognized input. A command with a registered argument matcher can also use the `color.argmatcher` color.

A matcher can identify known subcommands and flags. It does not guarantee that every positional argument is semantically highlighted. Arguments without a matcher are generally displayed with Clink's default input color.

## Add or change a matcher

The script uses a small helper to avoid repeating Clink API calls:

```lua
local function add_tool_matcher(command, subcommands, flags)
    local matcher = clink.argmatcher(command)
    if subcommands and #subcommands > 0 then
        matcher:addarg(subcommands)
    end
    if flags and #flags > 0 then
        matcher:addflags(flags)
    end
end
```

Before adding a value, verify it against the target tool's current official help or documentation. Do not invent flags or assume that every tool version supports the same options. Keep the matchers static: they must not execute commands, read project files, access the network, or collect telemetry.

## Limits

- Clink must be installed separately.
- Rufshift requires Clink 1.7.0 or newer for its native `.clinktheme` integration.
- CMD without Clink does not receive live semantic input highlighting.
- Tools not listed above still receive Clink's general command classification, but may not get tool-specific flag or subcommand colors.
