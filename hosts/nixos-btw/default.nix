{ inputs, lib, pkgs, ... }:
{
  # Generic "nixos-btw" base: no machine-specific tweaks in here.
  # Anything that only one laptop needs belongs in a specialisation
  # below, so this same config (and disk) can move between machines
  # and pick the right entry at boot.
  imports = [
    # Disk/boot layout for the portable install. Regenerate with
    # nixos-generate-config at install time if the disk changes;
    # the UUIDs here are from the previous install.
    ./hardware-configuration.nix
    ../../modules/nixos
  ];

  networking.hostName = "nixos-btw";

  # Dell specialisation is the default boot entry on this disk.
  # systemd-boot has no default-entry option, so pin loader.conf
  # after every bootloader install; the pattern matches the newest
  # generation's dell specialisation entry.
  boot.loader.systemd-boot.extraInstallCommands = ''
    ${pkgs.gnused}/bin/sed -i '/^default /d' /boot/loader/loader.conf
    echo 'default nixos-generation-*-specialisation-dell.conf' >> /boot/loader/loader.conf
  '';

  # Dell Latitude 7490 (ryoku). Boot this specialisation on the Dell;
  # the parent entry stays clean for any other machine.
  specialisation.dell.configuration = {
    imports = [
      inputs.nixos-hardware.nixosModules.dell-latitude-7490
    ];

    networking.hostName = lib.mkForce "ryoku";

    # Mandatory on this Dell: the system will not function without
    # these two i915 display-power params, period. (intel_idle
    # max_cstate was dropped: skipped with no instability.)
    # Do NOT move these into the generic parent: they hurt other
    # machines (e.g. the Acer, which uses xe).
    # Per-machine DMS/Niri display generation: Dell panel, not the
    # shared/generic output file.
    home-manager.users.balraj = { config, lib, ... }: {
      xdg.configFile."niri/dms/outputs.kdl".source = lib.mkForce
        (config.lib.file.mkOutOfStoreSymlink
          "${config.home.homeDirectory}/nixos-dotfiles/config/niri/dms/outputs.dell.kdl");
    };

    boot.kernelParams = [
      "i915.enable_dc=0"
      "i915.enable_psr=0"
    ];
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you see the session context date? 2026.
}
