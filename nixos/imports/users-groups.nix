{ pkgs, ... }:
{
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.allie = {
    isNormalUser = true;
    description = "Allie Sierra";
    extraGroups = [ 
        "networkmanager" 
        "wheel" 
        "mlocate"
        "libvirtd"
        "media"
        "jellyfin"
        "sonarr"
        "sabnzbd"
        "bazarr"
        "stash"
    ];
    shell = pkgs.zsh;
    packages = with pkgs; [
    #  thunderbird
    ];
    
  };

  users.groups.media.gid = 948;
}