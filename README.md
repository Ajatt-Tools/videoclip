![screenshot](https://github.com/Lemmmy/videoclip/assets/858456/855bff15-b0cd-4c12-a9ac-40a5e01d3b83)

# videoclip

[![Chat](https://img.shields.io/badge/chat-join-green)](https://tatsumoto-ren.github.io/blog/join-our-community.html)
![GitHub](https://img.shields.io/github/license/Ajatt-Tools/videoclip)
![GitHub top language](https://img.shields.io/github/languages/top/Ajatt-Tools/videoclip)
[![Patreon](https://img.shields.io/badge/support-patreon-orange)](https://tatsumoto.neocities.org/blog/donating-to-tatsumoto.html)

Easily create video and audio clips with mpv in a few keypresses.
Videoclips are saved as `.mp4` or `.webm`.
Subtitles can be embedded into the clips.

## Prerequisites

1) [Install mpv](https://mpv.io/installation/).
2) Add the directory where `mpv` is installed
   to the [PATH](https://www.mojeek.com/search?q=path+variable).

   If you're using GNU/Linux, this step is likely unnecessary
   because package managers (`apt`, `pacman`, etc.)
   place executable files to `/usr/bin` which is already added to the `PATH`.
   If you have installed `mpv` to a non-standard location,
   or if you're not using the GNU operating system,
   you need to make sure that `mpv` is added to the `PATH`.

## Installation

### Using git

Clone the repository to the `mpv/scripts` directory.
The command below works on the GNU operating system with `git` installed.

``` bash
git clone 'https://github.com/Ajatt-Tools/videoclip.git' ~/.config/mpv/scripts/videoclip
```

To update the user-script on demand later, you can execute:

``` bash
cd ~/.config/mpv/scripts/videoclip && git pull
```

### Using make

Clone the repository first, then install to `~/.config/mpv` by running:

``` bash
git clone 'https://github.com/Ajatt-Tools/videoclip.git'
cd videoclip
make install
```

The installation target copies the `videoclip/` directory to `~/.config/mpv/scripts/`.
If none exists, installs the example config to `~/.config/mpv/script-opts/videoclip.conf`.

To uninstall, run:

``` bash
make uninstall
```

To install to a different mpv config directory, set `PREFIX`:

``` bash
make PREFIX="$HOME/.config/mpv" install
```

### Development installation

Installing videoclip in development mode allows contributors to easily test their changes.
With this setup, changes to Lua files take effect when mpv restarts.

Clone the repository, then create a symlink from the `videoclip` directory to the mpv config directory.

Commands for GNU/Linux:

```bash
git clone 'https://github.com/Ajatt-Tools/videoclip.git'
mkdir -p ~/.config/mpv/scripts/
cd videoclip
bash scripts/symlink.sh
```

Set `MPV_CONFIG_DIR` to select a different configuration directory.
If the checkout is already installed, the script leaves it in place.
It replaces an old symlink or moves a different installation to the trash.

To update an existing installation, use `git` in the project folder:

```bash
git pull
```

Alternatively, [clone directly into mpv's scripts directory](#using-git).

### Manually

1) Download
   [the latest release](https://github.com/Ajatt-Tools/videoclip/releases)
   or [the master branch (trunk)](https://github.com/Ajatt-Tools/videoclip/archive/refs/heads/master.zip)
2) Extract the `videoclip/` directory from the zip file
   to your [mpv scripts](https://github.com/mpv-player/mpv/wiki/User-Scripts) directory.

| OS | Location |
| --- | --- |
| GNU/Linux | `~/.config/mpv/scripts/` |
| Windows | `C:/Users/Username/AppData/Roaming/mpv/scripts/` |

Note: in [Celluloid](https://www.archlinux.org/packages/community/x86_64/celluloid/)
user scripts are installed by switching to the "Plugins" tab
in the preferences dialog and dropping the files there.

<details>

<summary>Expected directory tree</summary>

```
~/.config/mpv/scripts
|-- other_addon_1
|-- other_addon_2
`-- videoclip
    |-- main.lua
    |-- config/
    |-- encoder/
    |-- tests/
    `-- ...
```

</details>

## Configuration

The config file should be created by the user, if needed.

| OS | Config location |
| --- | --- |
| GNU/Linux | `~/.config/mpv/script-opts/videoclip.conf` |
| Windows | `C:/Users/Username/AppData/Roaming/mpv/script-opts/videoclip.conf` |

If a parameter is not specified in the config file, the default value will be used.
mpv doesn't tolerate spaces before and after `=`.

The example configuration file is stored in
[`videoclip/config/default_config.conf`](videoclip/config/default_config.conf).
Release pages also provide it as `videoclip.conf`.

Copy it to your `script-opts` directory and edit it as needed.

### Key bindings

| OS | Config location |
| --- | --- |
| GNU/Linux | `~/.config/mpv/input.conf` |
| Windows | `C:/Users/Username/AppData/Roaming/mpv/input.conf` |

Add this line if you want to change the key that opens the script's menu.

```
c script-binding videoclip-menu-open
```

## Usage

- Open a file in mpv and press `c` to open the script menu.
- Follow the onscreen instructions. You need to set the `start point`,
`end point`, and then press `c` to create the clip.

It is possible to create silent videoclips.
To do that, first mute audio in mpv.
The default key binding is `m`.
Muted videoclips contain no audio tracks, rather than an audio track with silence.

If a video has visible subtitles, they will be embedded automatically.
Toggle them off in mpv if you don't want any subtitles to be visible.
The default key binding is `v`.

## Contributing

Install the project in [development mode](#development-installation) to easily test your changes.

### Lua formatting

Install [StyLua](https://github.com/JohnnyMorganz/StyLua)
from Arch Linux's [official repositories](https://archlinux.org/packages/?name=stylua):

```bash
sudo pacman -S stylua
```

Before committing, run `make format` to format code.
Use `make format-check` to check without modifying files.

### Running tests

From the repository root, run:

```bash
make test
```

This uses GNU Make and Bash to run the suites under Lua, LuaJIT, and headless mpv.
The runner links this checkout into a temporary mpv config directory, so no development installation is needed.
The mpv run must report `[videoclip] TESTS PASSED` and exit successfully.
The test input is generated with two audio tracks. No local media file is needed.

To run just the standalone tests:

```bash
lua tests/run.lua
luajit tests/run.lua
```

### Issues and pull requests

Do not create issues or pull requests
until you've discussed your intentions with us first in the
[chat](https://ajatt.top/blog/join-our-community.html).

You may open an issue after we've discussed it and agreed that it would be worth submitting one.

Before starting a new PR,
reach out in the chat and explain what you want to accomplish
so you don't spend time writing code that won't be accepted.

## Custom upload commands

Set `custom_upload_command` in the config to use another upload service, for example:

```ini
custom_upload_command=curl -F'file=@%f' https://0x0.st
```

Single and double quotes group text into one argument and are removed before execution.
Quoted text can be adjacent to unquoted text, and empty quoted arguments are preserved.
The other quote character stays literal inside a quoted group.
The `%f` placeholder is replaced with the clip path after parsing,
so spaces and quotes in that path do not split it into extra arguments.

Commands are passed directly to [mpv's subprocess command](https://mpv.io/manual/stable/#command-interface),
not through a shell.
Backslash escaping, variable expansion, wildcards, pipes, and redirection are not interpreted.
An unmatched quote groups the rest of the command without reporting an error.
Use a separate script if you need shell features.
