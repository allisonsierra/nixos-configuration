set dotenv-load
set export

_default:
  @just --list

deploy-nixos name:
  sudo cp nixos/hosts/{{name}}/*.nix /etc/nixos/
  sudo cp -r nixos/imports/ /etc/nixos/
  sudo nixos-rebuild switch

deploy-starship:
  cp home/.config/starship.toml ~/.config/starship.toml

alias deploy := deploy-nixos
alias update := upgrade-nixos
alias upgrade := upgrade-nixos

upgrade-nixos:
  # https://channels.nixos.org/
  # nix-channel --add https://channels.nixos.org/nixos-<version> nixos
  sudo nix-channel --update
  sudo nix-env --upgrade --always
  sudo nixos-rebuild switch --upgrade 

clean-nixos:
  sudo nix-collect-garbage --delete-older-than 7d

clean-nixos-boot:
  sudo nix-env --delete-generations old --profile /nix/var/nix/profiles/system && \
  sudo /nix/var/nix/profiles/system/bin/switch-to-configuration switch

clean-nixos-gcroots:
  sudo rm -rf /nix/var/nix/gcroots/auto/*

clean-nixos-full: upgrade-nixos clean-nixos-gcroots clean-nixos-boot clean-nixos