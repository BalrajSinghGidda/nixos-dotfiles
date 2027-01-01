{ pkgs
, inputs
, ...
}: {
  services.kdeconnect.enable = true;
  services.kdeconnect.indicator = true;

  home.packages = with pkgs; [
    # --- Wayland & Screenshot Tools ---
    grim
    slurp
    wl-clipboard
    brightnessctl
    pavucontrol

    # --- CLI & Terminal Utilities ---
    tmux
    zellij
    ripgrep
    fd

    # --- Nix & Development Tools ---
    nil
    nixpkgs-fmt
    caligula
    inputs.corner-table.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.ryofiles.packages.${pkgs.stdenv.hostPlatform.system}.ryofiles
  ];

  programs.dsearch = {
    enable = true;
    package = inputs.danksearch.packages.${pkgs.stdenv.hostPlatform.system}.dsearch.overrideAttrs (_: {
      vendorHash = "sha256-MkRBJPsHHgH2z/hTt8Z6SM/+KNQ8PuipBALW8qbJldE=";
    });
  };
}
