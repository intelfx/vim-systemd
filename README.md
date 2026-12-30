# vim-systemd-syntax

Syntax highlighting and filetype detection for the configuration files of systemd and udev.

## Features

* Knows all sections and directives of systemd v263.
* Values are validated in the same way as in the parsers of systemd as far as that is possible
  with regular expressions. Everything that systemd would reject is highlighted as an error.
* Press `K` on a directive to open its description in the manual page.

The following files are supported, including their drop-ins:

* units: `*.service`, `*.socket`, `*.timer`, etc.
* network configuration:
  * `*.network`
  * `*.netdev`
  * `*.link`
  * `*.dnssd`
  * `*.dns-delegate`
* other per-object configuration:
  * `*.nspawn`
  * `*.oomrule`
  * `repart.d/*.conf`
  * `sysupdate.d/*.{transfer,feature}` and `sysupdate.*.component`
* global configuration: `/etc/systemd/*.conf`. Each of these files has its own filetype,
  such as `systemdjournaldconf` for `journald.conf`.
* udev:
  * `rules.d/*.rules`
  * `hwdb.d/*.hwdb`
  * `udev.conf`
  * `iocost.conf`
* `install.conf` and `uki.conf` in `/etc/kernel/`

Podman quadlets are highlighted as units, but their own sections are not validated.

## Installation

Use your favorite Vim plugin manager, or clone this repository into a package directory:

    git clone https://github.com/wgwoods/vim-systemd-syntax ~/.vim/pack/plugins/start/vim-systemd-syntax

If you copy the files manually, `syntax/shared/` is required as well, because it contains the
definitions which are shared by all filetypes.

## Development

* `tools/syntax-errors` lists everything that is highlighted as an error in the given files.
* `tools/syntax-dump` prints the names of the syntax groups in a file.
* `tools/run-tests` checks the samples in `test/`. A line must be highlighted as an error if it
  follows a `# error` comment, and must not be highlighted as an error otherwise.
* `tools/parser-diff` compares the syntax definitions with the actual parsers. This requires a
  systemd source tree with a build directory:
  * `tools/parser-diff --directives ~/systemd all` compares the lists of directives. Start with
    this when updating to a new version of systemd.
  * `tools/parser-diff ~/systemd all` tries many different values with each directive.
  * `tools/parser-diff --by-parser --strict --words '.*' ~/systemd unit` does the same with all
    words from the source and the manual pages, to find values which were added. This takes
    several minutes.

## License

Distributed under the same terms as `vim` itself.
