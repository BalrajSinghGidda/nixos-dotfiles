{ config
, inputs
, lib
, ...
}:
let
  dotfiles = "${config.home.homeDirectory}/nixos-dotfiles/config";
  create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
  configs = {
    kitty = "kitty";
    qt5ct = "qt5ct";
    qt6ct = "qt6ct";
  };
in
{
  imports = [
    inputs.dms.homeModules.default
  ];

  # Enable DankMaterialShell
  programs.dank-material-shell = {
    enable = true;
    enableSystemMonitoring = true;
  };

  systemd.user.targets.niri-session = {
    Unit = {
      Description = "Niri compositor session";
      BindsTo = [ "graphical-session.target" ];
      After = [ "graphical-session-pre.target" ];
      Before = [ "graphical-session.target" ];
    };
  };

  # Out-of-store symlink for configs. Niri files are linked one by
  # one (not the whole directory) so outputs.kdl can be generated
  # per machine: generic by default, overridden by a specialisation
  # (e.g. dell) in hosts/nixos-btw/default.nix.
  xdg.configFile =
    (builtins.mapAttrs
      (name: subpath: {
        source = create_symlink "${dotfiles}/${subpath}";
        recursive = true;
      })
      configs)
    // (builtins.listToAttrs (map
      (file: {
        name = "niri/${file}";
        value.source = create_symlink "${dotfiles}/niri/${file}";
      })
      [
        "config.kdl"
        "dms/alttab.kdl"
        "dms/binds.kdl"
        "dms/colors.kdl"
        "dms/cursor.kdl"
        "dms/layout.kdl"
        "dms/windowrules.kdl"
        "dms/wpblur.kdl"
      ]))
    // {
      "niri/dms/outputs.kdl".source = lib.mkDefault
        (create_symlink "${dotfiles}/niri/dms/outputs.generic.kdl");
    };

  # old way:
  #  xdg.configFile."niri/config.kdl".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-dotfiles/config/niri/config.kdl";
}
