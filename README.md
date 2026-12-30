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

You can install `wgwoods/vim-systemd-syntax` pretty easily with your favorite
Vim plugin manager. (If you don't have one already,
[vim-plug](https://github.com/junegunn/vim-plug) is nice and simple.)

This should probably work too:

    mkdir -p ~/.vim/plugin
    cd ~/.vim/plugin
    git clone https://github.com/wgwoods/vim-systemd-syntax

Or you can just drop the three `.vim` files in `~/.vim/syntax`,
`~/.vim/ftdetect`, and `/.vim/ftplugin` manually. I'm sure you'll figure it
out, you red-hot vim hacker you.

## TODO

* Add missing directives?
  (I haven't updated this since 2011. Pull requests welcome!)
* Generate syntax from `/usr/lib/systemd/systemd --dump-config`
  so it's always up-to-date
    * Heck why doesn't [systemd] do that as part of its build?
* Contribute script to [systemd] that generates `syntax/systemd.vim` for us
* Retire to a life of leisure

[systemd]: https://github.com/systemd/systemd/

## License

Distributed under the same terms as `vim` itself.
