{
  description = "Velvet design-token theme modules for NixOS, Home Manager, and Hyprland";

  outputs = { self }: {
    homeManagerModules = {
      default = import ./modules/home-manager/default.nix;
      core = import ./modules/home-manager/core.nix;
      gtk = import ./modules/home-manager/gtk.nix;
      qt = import ./modules/home-manager/qt.nix;
      fzf = import ./modules/home-manager/fzf.nix;
      starship = import ./modules/home-manager/starship.nix;
      strata = import ./modules/home-manager/strata.nix;
      opencode = import ./modules/home-manager/opencode.nix;
      chrome = import ./modules/home-manager/chrome.nix;
      obsidian = import ./modules/home-manager/obsidian.nix;
    };

    nixosModules = {
      default = import ./modules/nixos/default.nix;
      core = import ./modules/nixos/core.nix;
      sddm = import ./modules/nixos/sddm.nix;
      grub = import ./modules/nixos/grub.nix;
    };
  };
}
