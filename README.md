# herdr-tab-title

A zsh hook that names [Herdr](https://herdr.dev) tabs the way cmux does: the current directory at the prompt, and the command while one runs.

| Shell is | Tab label |
|---|---|
| at the prompt in `~/work/app` | `~/work/app` |
| running `sleep 3` | `sleep 3` |
| in a deep directory | `…/` and the end of the path, 32 characters at most |

Tabs you name yourself are left alone. Clear the name and the hook takes over again.

Tested with Herdr 0.9.5 on macOS.

## Install

Needs zsh, Herdr and `jq` (`brew install jq` if `command -v jq` finds nothing).

```sh
git clone https://github.com/opi-smccoole/herdr-tab-title.git ~/work/herdr-tab-title
echo 'source ~/work/herdr-tab-title/herdr-tab-title.zsh' >> ~/.zshrc
```

Any directory works, as long as the `source` line matches it.

So that Herdr doesn't ask for a name on each new tab, set this in `~/.config/herdr/config.toml` (if there is already a `[ui]` section, add the line to it):

```toml
[ui]
prompt_new_tab_name = false
```

Run `herdr server reload-config` if Herdr is already running, then open a new shell. Outside Herdr the script does nothing.

To change the maximum label length, set `HERDR_TAB_TITLE_MAX` before the `source` line.

## Update

```sh
git -C ~/work/herdr-tab-title pull
```

Then open a new shell.

## Limits

- It shows the command line you typed, not titles a program sets for itself.
- In a tab split into several shells, the last one to print a prompt or start a command names the tab.
- It keeps the last name it set for each tab in `~/.local/state/herdr-tab-titles/`, to tell its own names from yours.

## Remove

Delete the `source` line from `~/.zshrc` and the `prompt_new_tab_name` line from Herdr's config, then:

```sh
trash ~/.local/state/herdr-tab-titles ~/work/herdr-tab-title
```

## License

[MIT](LICENSE)
