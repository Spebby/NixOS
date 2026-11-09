{
  my.apps._.steam = {
    nixos =
      { pkgs, ... }:
      let
        steamFixed = pkgs.steam.overrideAttrs (old: {
          postInstall = (old.postInstall or "") + ''
            substituteInPlace $out/share/applications/steam.desktop \
              --replace-fail 'PrefersNonDefaultGPU=true' 'PrefersNonDefaultGPU=false' \
              --replace-fail 'X-KDE-RunOnDiscreteGpu=true' 'X-KDE-RunOnDiscreteGpu=false'
          '';
        });
      in
      {
        programs.steam = {
          package = steamFixed;
          extraPackages = [ pkgs.steamtinkerlaunch ];
        };
      };

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        cfg = config.my.apps._.steam;
      in
      {
        options.my.apps._.steam = {
          includeCliTools = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Install steam-tui and steamcmd.";
          };
        };

        config = {
          home.packages = lib.optionals cfg.includeCliTools [
            pkgs.steam-tui
            pkgs.steamcmd
          ];
        };
      };
  };
}
