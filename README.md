# BBSConsoleRunner

BBSConsoleRunner is a Bash wrapper for running native Linux console applications as BBS door programs.

Originally developed for the Cyber Sword BBS, it provides a simple, reusable framework for integrating console applications into bulletin board systems while supporting per-user save data, username sanitization, logging, and configurable launch options.

Although written and tested with Synchronet, the overall approach can be adapted to other BBS software that provides compatible dropfiles and environment variables.

---

## Features

* Run native Linux console applications as BBS doors.
* Read the current BBS user from the Synchronet `XTRN.DAT` dropfile.
* Create isolated save directories for each user and game.
* Automatically sanitize usernames for safe filesystem use.
* Maintain a persistent username mapping file.
* Launch applications from a simple configuration file.
* Optional debug logging.
* GPLv3 licensed.

---

## Directory Layout

```
BBSConsoleRunner/
├── bbsconsolerunner.sh
├── bbsconsolegames.conf.example
├── README.md
├── LICENSE
├── games/
├── logs/
└── saves/
```

Runtime-generated files such as `logs/`, `saves/`, and `usernames.map` are intentionally excluded from version control.

---

## Requirements

* Linux
* Bash
* A BBS package that provides a compatible dropfile (Synchronet is the reference implementation)
* A console-compatible terminal (ANSI recommended)

---

## Installation

Clone the repository:

```bash
git clone https://github.com/jordanjm/BBSConsoleRunner.git
```

Copy the example configuration:

```bash
cp bbsconsolegames.conf.example bbsconsolegames.conf
```

Edit `bbsconsolegames.conf` for your local installation.

---

## Configuration

The configuration file uses the following format:

```text
game_name|path|supports_save|default_args
```

Example:

```text
nethack|/usr/games/nethack|true|
moon-buggy|/usr/games/moon-buggy|false|
vitetris|/usr/games/vitetris|false|--no-score
```

Most paths in the example configuration assume games were installed from standard Ubuntu or Debian repositories under `/usr/games`.

Adjust paths as needed for your operating system or installation.

### supports_save

* **true** — This application is a good candidate for BBSConsoleRunner because it benefits from per-user save handling.
* **false** — This application does not require per-user save handling. Launch it directly from your BBS configuration.

---

## Usage

Typical usage from a BBS external program definition:

```bash
bbsconsolerunner.sh <game_name>
```

Enable debug logging:

```bash
bbsconsolerunner.sh -d <game_name>
```

Display version information:

```bash
bbsconsolerunner.sh -v
```

Display help:

```bash
bbsconsolerunner.sh -h
```

---

## Games directory

### games/

The `games/` directory is reserved for locally installed console applications, wrapper scripts, or software that is not installed through your operating system's package manager.

Most applications can be installed from your Linux distribution and referenced directly from locations such as `/usr/games`. In those cases, the `games/` directory is not required.

This directory is intentionally excluded from version control, allowing each BBS operator to install and manage local applications independently without modifying the BBSConsoleRunner repository.

---

## Save Directories

For games that support persistent saves, BBSConsoleRunner creates a dedicated directory for each user:

```text
saves/<game>/<username>/
```

The wrapper changes to this directory before launching the application, allowing save files to remain isolated between users.

---

## Username Mapping

Usernames are normalized to lowercase and sanitized for filesystem safety.

The original username and sanitized version are stored in:

```text
usernames.map
```

This mapping ensures that users always receive the same save directory while avoiding invalid filesystem characters.

---

## Logging

When debug mode is enabled, BBSConsoleRunner writes diagnostic information to its log file, including:

* Username mapping
* Selected save directory
* Working directory
* Executed command

---

## Synchronet Notes

BBSConsoleRunner expects Synchronet to provide the `SBBSNODE` environment variable.

The wrapper reads the current username from:

```text
$SBBSNODE/XTRN.DAT
```

using the third line of the file, which contains the logged-in user's name.

---

## Current Status

BBSConsoleRunner is actively used in production on the Cyber Sword BBS to launch a variety of native Linux console applications, including roguelikes, classic arcade games, board games, puzzles, and educational software.

The project continues to evolve as additional console applications and features are added.

---

## License

BBSConsoleRunner is released under the GNU General Public License Version 3 (GPLv3) or, at your option, any later version.

