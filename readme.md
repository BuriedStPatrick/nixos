# NixOS Config

This is my NixOS build config. I am still figuring out best practices and such and how to make things.

The goals are to keep it:

1. Portable.
2. Easy to set up, build and maintain.
3. Opinionated with consistent ways to configure things.

![Desktop screenshot](./docs/desktop.png)

> Note that this assumes a lot at the moment:
> 1. Your name is patrick.
> 2. You have your NixOS config at ~/nixos
> 3. You have a thinkpad with my exact hardware specs.

Obviously don't use this repo for more than inspiration for your own setup. I'm working on modularizing it into opinionated flakes.

> NOTE: I'm moving a lot of my configs to [BuryOS][1], doing my best to document how to use each flake module. They are all entirely portable, but many also rely on home-manager.

## Build

```bash
# First time, assume this repo is at ~/nixos
# Pick either 'bladestealth' or 'thinkpad' as HOST
sudo nixos-rebuild switch --flake ${HOME}/nixos#<HOST>

# Consecutive builds
nixbuild
```

## Update system

```bash
# Updates the flake. Remember to nixbuild afterwards to apply changes.
nixupdate
```

## Edit flake

```bash
nixedit
```

## Clean up old generations

```bash
nixclean
```

[1]: https://github.com/orgs/bury-os/repositories
