# DON'T EDIT THIS FILE IN /etc/nixos/configuration.nix
# EDIT THIS from github.com/allisonsierra/nixos-configuration
# AND DEPLOY VIA `just deploy-nixos ajax`
#
# NOTE: This file ignores /etc/nixos/hardware-configuration.nix. Move 
# those configurations to this file.
#
# media01 Nix0S VM running on Ajax
#
# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [ 
    (modulesPath + "/profiles/qemu-guest.nix")
    ./hardware-configuration.nix
    ./imports/common.nix
    ./imports/coredns-caching.nix
    ./imports/dwm-xfce.nix
    ./imports/extra-hosts.nix
    ./imports/fonts.nix
    ./imports/localization.nix
    ./imports/users-groups.nix
  ];

  # Bootloader.
  boot.loader.grub.enable = true;
  boot.loader.grub.device = "/dev/vda";
  boot.loader.grub.useOSProber = true;

  # Auto Updates
  system.autoUpgrade = {
    enable = true;
    dates = "02:00";
    randomizedDelaySec = "45min";
    allowReboot = true;  # Set to true if you want automatic reboots
  };

  # Networking
  networking.hostName = "media01"; 
  networking.networkmanager.enable = true;

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Open ports in the firewall.
   networking.firewall.allowedTCPPorts = [ 22 80 443 ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  
  networking.useDHCP = false;
  networking.interfaces.enp1s0.ipv4.addresses = [ {
    address = "172.16.1.72";
    prefixLength = 24;
  } ];
  networking.defaultGateway = "172.16.1.1";
  networking.nameservers = ["127.0.0.1" "4.2.2.2" "8.8.8.8"];

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    
    # System
    vim
    cifs-utils
    wget
    curl
    htop
    rclone
    lshw
    gnome-keyring
    via
    file-roller
    p7zip
    keepass
    sysbench
    chromium
    dnsutils
    mangohud
    mission-center
    cloud-utils

    # Disk usage analyzers
    baobab
    qdirstat

    # Display
    autorandr
    arandr

    # Dev
    git
    rustup
    direnv
    starship

    (vscode-with-extensions.override {
      vscodeExtensions =
        with vscode-extensions;
        [
          bbenoist.nix
          mkhl.direnv
          github.vscode-github-actions
          github.vscode-pull-request-github
          golang.go
          hashicorp.terraform
          rust-lang.rust-analyzer
          tamasfe.even-better-toml
          skellock.just
          davidanson.vscode-markdownlint
          usernamehw.errorlens
        ]
        ++ pkgs.vscode-utils.extensionsFromVscodeMarketplace [
          {
            name = "rustowl-vscode";
            publisher = "cordx56";
            version = "0.1.3";
            sha256 = "1z90in9kf3xh8bgsk678k22vnz86i7mfy4ckph915m37rpim7243";
          }
        ];
    })

    # Media
    vlc
    mpv
    handbrake
    ristretto

  ];

  # Stash
  services.stash = {
    enable = true;
    user = "stash";
    group = "stash";
    package = pkgs.stash;
    dataDir = "/var/lib/stash";
    username = "admin";
    passwordFile = "/home/stash/.stash/password";
    jwtSecretKeyFile = "/home/stash/.stash/jwtsecretkeyfile";
    sessionStoreKeyFile = "/home/stash/.stash/sessionstorekeyfile";
    
  };

  services.sonarr.enable = true;
  services.radarr.enable = true;
  services.bazarr.enable = true;
  services.sabnzbd.enable = true;
  services.jellyfin.enable = true;
  #services.unifi.enable = true;

  services.nginx = {
    enable = true;
    recommendedProxySettings = true;

    virtualHosts."jellyfin" = {
      locations."/" = {
        proxyPass = "http://127.0.0.1:8096";
      };
    };

    virtualHosts."radarr" = {
      locations."/" = {
        proxyPass = "http://127.0.0.1:7878";
      };
    };

    virtualHosts."sonarr" = {
      locations."/" = {
        proxyPass = "http://127.0.0.1:8989";
      };
    };

    virtualHosts."sabnzbd" = {
      locations."/" = {
        proxyPass = "http://127.0.0.1:8085";
      };
    };

    virtualHosts."stash" = {
      locations."/" = {
        proxyPass = "http://127.0.0.1:9999";
      };
    };

    virtualHosts."bazarr" = {
      locations."/" = {
        proxyPass = "http://127.0.0.1:6767";
      };
    };
    
  };


  # Filesystems
  fileSystems."/mnt/argos/rw/video" =
  { device = "media02-video";
    fsType = "virtiofs";
    options = [
      "rw"
      "relatime"
    ];
  };

  fileSystems."/mnt/argos/rw/misc" =
  { device = "media02-misc";
    fsType = "virtiofs";
    options = [
      "rw"
      "relatime"
    ];
  };

  fileSystems."/mnt/media01/video" =
  { device = "media01-video";
    fsType = "virtiofs";
    options = [
      "rw"
      "relatime"
    ];
  };

  fileSystems."/mnt/argos/rw/video/Television" =
  { device = "/mnt/media01/video/Television";
    fsType = "virtiofs";
    options = [
      "bind"
      "rw"
      "relatime"
    ];
  };
#
  #fileSystems."/games" =
  #  { device = "/dev/disk/by-uuid/aa945901-50ba-455f-8b1a-3cb13af46693";
  #    fsType = "ext4";
  #  };
#
  #fileSystems."/boot" =
  #  { device = "/dev/disk/by-uuid/60D4-430E";
  #    fsType = "vfat";
  #    options = [ "fmask=0077" "dmask=0077" ];
  #  };
#
  #fileSystems."/mount/media01" =
  #  { device = "/dev/disk/by-uuid/2b62aa5a-f95a-4de6-82f6-2561d42b09cd";
  #    fsType = "ext4";
  #  };
#
  #fileSystems."/mount/media02" =
  #  { device = "/dev/disk/by-uuid/ebea71ad-d3a8-434a-bb02-abe13862d550";
  #    fsType = "ext4";
  #  };
#
  #fileSystems."/mount/data01" =
  #  { device = "/dev/disk/by-uuid/65987a3d-f097-4612-9092-3db0591b9ffd";
  #    fsType = "ext4";
  #  };
#
  #fileSystems."/mount/data02" =
  #  { device = "/dev/disk/by-uuid/8a3ca63a-a06a-4d75-a513-6dee778a85a2";
  #    fsType = "ext4";
  #  };
#
  #swapDevices =
  #  [ { device = "/dev/disk/by-uuid/de4a1080-a8ec-4593-9429-d04b615c31f6"; }
  #  ];
#

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?

}
