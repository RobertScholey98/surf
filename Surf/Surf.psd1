@{
    RootModule           = 'Surf.psm1'
    ModuleVersion        = '0.6.0'
    GUID                 = 'ffbb58b2-9820-4242-85ec-50fb26b0fc9f'
    Author               = 'Rob Scholey'
    Copyright            = '(c) 2026 Rob Scholey. All rights reserved.'
    Description          = 'An interactive directory navigator and Git worktree manager for the terminal. Browse with arrow keys, cd with Enter, plus favourites, a blacklist, recursive folder search, custom commands and terminal tab/pane integration. Windows (PowerShell 5.1 and 7) and macOS/Linux (pwsh, with zsh/bash shell integration).'
    PowerShellVersion    = '5.1'
    CompatiblePSEditions = @('Desktop', 'Core')
    FunctionsToExport    = @('surf')
    CmdletsToExport      = @()
    VariablesToExport    = @()
    AliasesToExport      = @()
    PrivateData          = @{
        PSData = @{
            Tags         = @('TUI', 'navigation', 'filesystem', 'directory', 'interactive', 'worktree', 'Windows', 'macOS', 'Linux')
            LicenseUri   = 'https://github.com/RobertScholey98/surf/blob/main/LICENSE'
            ProjectUri   = 'https://github.com/RobertScholey98/surf'
            ReleaseNotes = '0.6.0: macOS and Linux support. Surf runs under pwsh on any platform: state lives in ~/.config/surf, drives list / and mounted volumes, Del moves items to the Trash (Finder on macOS, gio on Linux), T and pane commands open tmux windows/panes, iTerm2 tabs/splits or Terminal.app windows, and background processes are tree-killed without Windows job objects. The compiled process helper now loads lazily on first use, trimming import time. install.sh gives macOS a one-command install (Homebrew pwsh + module + a zsh/bash surf function that cds the Unix shell via SURF_CD_FILE). 0.5.4: adds surf -v, surf -Version, and surf version for printing the loaded module version without opening the navigator. 0.5.3: adds surf update, which installs or updates the CurrentUser PowerShell Gallery release without modifying a development checkout. Documentation now covers Gallery installation, release-versus-development workflows, discoverable command chains, and Git/GitHub authentication. 0.5.2: restores current PowerShell 7 compatibility for the compiled background-process helper and improves cross-edition CI coverage. 0.5.1: worktree badges also show how many commits a worktree is behind the default branch (as last fetched). 0.5.0: worktree rows in the management area carry a right-hand status badge (N changed, N unpushed) showing uncommitted files and commits no remote has - blank when clean. 0.4.2: new local branches are created with --no-track, so git push no longer targets the base branch (origin/master) under the wrong name. 0.4.1: worktree operations show a live spinner with elapsed seconds while git works (removing a large worktree visibly makes progress instead of looking frozen), git runs with stdin closed and terminal prompts disabled so it errors instead of hanging, and failures surface git''s own fatal/error line in the footer. 0.4.0: git worktree management. W opens a worktree area inside any git repo: Enter browses into a worktree, N creates a new local branch+worktree (Enter at the base prompt means latest default branch, fetched), R checks out a remote branch or open PR (via gh when installed) into a new worktree, D removes a worktree AND its local branch behind confirms (extra confirm on uncommitted changes; main worktree never removable). Stale registrations auto-prune; linked worktrees show as a pinned group while browsing the repo.'
        }
    }
}
