{
  my.apps._.voip.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.my.apps._.voip;
    in
    {
      options.my.apps._.voip = {
        discord = {
          enable = lib.mkEnableOption "Discord" // {
            default = true;
          };

          canary = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Use Discord Canary instead of stable Discord.";
          };

          withOpenASAR = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Build Discord with OpenASAR enabled.";
          };

          withVencord = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Build Discord with Vencord enabled.";
          };
        };

        useCustomClients = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Install alternative Discord clients.";
        };

        webcord = {
          enable = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Install WebCord alternative Discord client.";
          };

          withVencord = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Use the WebCord build with Vencord.";
          };
        };

        fluxer = {
          enable = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Install Fluxer.";
          };

          canary = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Use Fluxer Canary instead of stable Fluxer.";
          };
        };
      };

      config = {
        home.packages =
          lib.optionals cfg.discord.enable [
            (
              if cfg.discord.canary then
                pkgs.discord-canary
              else
                pkgs.discord.override { inherit (cfg.discord) withOpenASAR withVencord; }
            )
          ]
          ++ lib.optionals cfg.webcord.enable [
            (if cfg.webcord.withVencord then pkgs.webcord-vencord else pkgs.webcord)
          ]
          ++ lib.optionals cfg.fluxer.enable [
            (if cfg.fluxer.canary then pkgs.fluxer-canary else pkgs.fluxer)
          ]
          ++ lib.optionals cfg.useCustomClients [ pkgs.vesktop ];
      };
    };
}
