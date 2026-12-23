-- Rufshift developer command matchers for Clink.
-- Clink embeds Lua 5.2. This file registers static completion/colouring rules only.
-- It does not launch commands, read files, or access the network.

local function add_tool_matcher(command, subcommands, flags)
    local matcher = clink.argmatcher(command)
    if subcommands and #subcommands > 0 then
        matcher:addarg(subcommands)
    end
    if flags and #flags > 0 then
        matcher:addflags(flags)
    end
end

-- Rust / Cargo.
add_tool_matcher('cargo', {
    'add', 'bench', 'build', 'check', 'clean', 'clippy', 'doc', 'fetch',
    'fix', 'fmt', 'generate-lockfile', 'init', 'install', 'locate-project',
    'login', 'logout', 'metadata', 'new', 'package', 'pkgid', 'publish',
    'remove', 'report', 'run', 'rustc', 'rustdoc',
    'search', 'test', 'tree', 'uninstall', 'update', 'vendor', 'verify-project'
}, {
    '--all', '--all-targets', '--bench', '--bin', '--example', '--features',
    '--help', '--locked', '--manifest-path', '--offline', '--package',
    '--release', '--quiet', '--verbose', '--version', '--workspace'
})

-- .NET SDK.
add_tool_matcher('dotnet', {
    'add', 'build', 'clean', 'format', 'help', 'list', 'new', 'nuget',
    'pack', 'publish', 'remove', 'restore', 'run', 'sln', 'test', 'tool',
    'vstest', 'workload'
}, {
    '--configuration', '--framework', '--help', '--no-build', '--no-restore',
    '--output', '--property', '--runtime', '--verbosity', '--version'
})

-- CMake.
add_tool_matcher('cmake', {}, {
    '--build', '--fresh', '--graphviz', '--install', '--open', '--preset',
    '--workflow', '-E', '-G', '-S', '-B', '-P', '--build-config',
    '--target', '--parallel', '--verbose', '--version', '--help'
})

-- Node.js package tooling.
add_tool_matcher('npm', {
    'access', 'audit', 'cache', 'ci', 'config', 'dedupe', 'diff', 'dist-tag',
    'docs', 'doctor', 'exec', 'explain', 'explore', 'fund', 'help', 'init',
    'install', 'link', 'login', 'logout', 'ls', 'outdated', 'owner', 'pack',
    'ping', 'pkg', 'prefix', 'profile', 'prune', 'publish', 'rebuild', 'repo',
    'restart', 'root', 'run', 'search', 'set', 'shrinkwrap', 'star', 'stars',
    'start', 'stop', 'team', 'test', 'uninstall', 'unpublish', 'unstar', 'update',
    'version', 'view', 'whoami'
}, {
    '--global', '--help', '--offline', '--omit', '--production', '--save-dev',
    '--silent', '--version', '--workspace'
})

add_tool_matcher('npx', {}, { '--yes', '--no-install', '--package', '--quiet' })

-- GitHub CLI.
add_tool_matcher('gh', {
    'auth', 'browse', 'codespace', 'completion', 'config', 'extension', 'gist',
    'issue', 'org', 'pr', 'project', 'release', 'repo', 'run', 'search',
    'secret', 'ssh-key', 'status', 'variable', 'workflow'
}, {
    '--help', '--hostname', '--json', '--jq', '--limit', '--repo', '--template', '--web'
})

-- Godot command line.
add_tool_matcher('godot', {}, {
    '--editor', '--headless', '--path', '--quit', '--verbose', '--version', '--rendering-method'
})

-- Roblox development toolchain.
add_tool_matcher('rojo', {
    'build', 'doc', 'fmt', 'init', 'plugin', 'serve', 'sourcemap', 'syncback', 'upload'
}, {
    '--color', '--output', '--project', '--verbose', '--version', '--help'
})

add_tool_matcher('wally', {
    'init', 'install', 'update', 'publish', 'login', 'logout', 'package', 'package-info'
}, {
    '--list', '--output', '--token', '--help', '--version'
})

add_tool_matcher('lune', {
    'build', 'list', 'run', 'setup'
}, {
    '--help', '--version', '--profile', '--output', '--target'
})
