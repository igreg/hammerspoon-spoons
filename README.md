# hammerspoon-spoons

[Hammerspoon](https://www.hammerspoon.org) spoons, laid out so
[SpoonInstall](https://www.hammerspoon.org/Spoons/SpoonInstall.html) can install them directly.

## Spoons

| Spoon | Description |
|---|---|
| [ReloadOnChange](Source/ReloadOnChange.spoon/init.lua) | Reloads the configuration when the content of a watched file changes, not on every save. |

## Using a spoon

Register this repository with SpoonInstall, then install and start a spoon by name:

```lua
hs.loadSpoon("SpoonInstall")

spoon.SpoonInstall.repos.igreg = {
	url = "https://github.com/igreg/hammerspoon-spoons",
	desc = "igreg's spoons",
	branch = "main",
}

spoon.SpoonInstall:andUse("ReloadOnChange", { repo = "igreg", start = true })
```

SpoonInstall only downloads a spoon that is not installed yet. To pick up a new version, delete
`~/.hammerspoon/Spoons/<Name>.spoon` and reload.

### ReloadOnChange

By default it watches every `.lua` file under `~/.hammerspoon`, including the installed spoons.
Saving a file without changing it, or a change to a non-Lua file, does not trigger a reload.

| Setting | Default | Purpose |
|---|---|---|
| `watch_paths` | `{ hs.configdir }` | Directories or files to watch. |
| `file_pattern` | `"%.lua$"` | Lua pattern a file's path must match to be watched. |

Set them with `config` in `andUse`, for example `config = { file_pattern = "%.lua$" }`. You can
also bind a hotkey that reloads straight away with
`hotkeys = { reloadConfiguration = { { "ctrl", "alt", "cmd" }, "r" } }`.

## Layout

| Path | Contents |
|---|---|
| `Source/<Name>.spoon/` | The source of each spoon. Edit these. |
| `Spoons/<Name>.spoon.zip` | Built zips that SpoonInstall downloads. |
| `docs/docs.json` | The index SpoonInstall reads to find each spoon. |

After changing anything in `Source/`, run `./build.sh` and commit the rebuilt zip and
`docs/docs.json` with your change. The build needs `zip` and `jq`.
