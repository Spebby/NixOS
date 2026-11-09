{ inputs, __findFile, ... }: {
  den.hosts.x86_64-linux.fio = {
    users = {
      thom = { };
    };
    instantiate =
      args: inputs.nixpkgs-patcher.lib.nixosSystem ({ nixpkgsPatcher.inputs = inputs; } // args);

    displays = {
      DP-1 = {
        primary = true;
        vrr = false;
        wallpaper = ../../../assets/backgrounds/winter-forest-placeholder.png;
      };
    };
  };

  den.aspects.fio = {
    includes = [
      <my/boot/secure>
      <my/boot/graphical>
      <my/login/sddm>
      <my/system/filesystems/ntfs>

      <my/profiles/desktop>
      <my/bluetooth>
      <my/gaming/max>
      <my/gaming/replays>
      <my/graphics>

      #<my/services/plex>
      #<my/ai/llama>
      <my/desktops/cosmic>
      <my/desktops/gnome>
    ];

    nixos =
      { pkgs, lib, ... }:
      let
        winter-bg = pkgs.runCommand "winter-bg.mp4" { } ''
          cp ${../../../assets/backgrounds/winter-forest-snow-moewalls-com.mp4} $out
        '';
        winter-placeholder = pkgs.runCommand "winter-placeholder.png" { } ''
          cp ${../../../assets/backgrounds/winter-forest-placeholder.png} $out
        '';
      in
      {
        imports = [
          inputs.nixos-hardware.nixosModules.common-cpu-amd-raphael-igpu
          inputs.nixos-hardware.nixosModules.common-pc-ssd

          ./_disko.nix
          ./_hardware-configuration.nix
          ../_common
        ];

        nix.settings.trusted-users = [ "thom" ];
        nixpkgs.config.cudaSupport = true;
        boot = {
          plymouth = {
            theme = "cuts_alt";
            themePackages = with pkgs; [
              (adi1090x-plymouth-themes.override { selected_themes = [ "cuts_alt" ]; })
            ];
            extraConfig = "DeviceScale=1.5";
          };

          kernelPackages = pkgs.linuxPackages_latest;
        };

        nix.gc = {
          dates = lib.mkForce "weekly";
          options = lib.mkForce "--delete-older-than 7d";
        };

        fonts = {
          enableDefaultPackages = true;
          packages = [ pkgs.jetbrains-mono ];
        };

        networking = {
          hostId = "4e98920d";
          # Make the machine use Blocky
          #nameservers = [ "127.0.0.1" ];
          # block NetworkManager replace the DNS server
          #networkmanager.dns = "none";
        };

        services = {
          auto-cpufreq.enable = false;
          tlp.enable = false;
          displayManager.defaultSession = "cosmic";
          hardware.openrgb = {
            enable = true;
            motherboard = "amd";
          };

          blocky = {
            enable = true;
            settings = {
              # DNS traditionally uses UDP port 53 for DNS queries & TCP 53 as fallback
              ports.dns = 53;

              # defines where blocky sends non-blocked DNS queries
              upstreams.groups.default = [
                "https://one.one.one.one/dns-query"
                "https://dns.quad9.net/dns-query"
              ];
              # For initially solving DoH/DoT Requests when no system Resolver is available.
              bootstrapDns = {
                upstream = "https://one.one.one.one/dns-query";
                ips = [
                  "1.1.1.1"
                  "1.0.0.1"
                ];
              };

              caching = {
                minTime = "5m";
                maxTime = "30m";
                prefetching = true;
              };

              blocking = {
                denylists = {
                  ads = [ "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts" ];
                  social-media = [
                    "youtube.com"
                    "*.youtube.com"
                    "youtu.be"
                    "*.youtu.be"
                    "instagram.com"
                    "*.instagram.com"
                  ];
                };

                clientGroupsBlock.default = [
                  "ads"
                  "social-media"
                ];
              };
            };
          };

          samba = {
            enable = true;
            openFirewall = true;
            settings = {
              global = {
                "workgroup" = "WORKGROUP";
                "server string" = "smbnix";
                "netbios name" = "smbnix";
                "security" = "user";
                #"use sendfile" = "yes";
                #"max protocol" = "smb2";
                # note: localhost is the ipv6 localhost ::1
                "hosts allow" = "192.168.0. 127.0.0.1 localhost";
                "hosts deny" = "0.0.0.0/0";
                "guest account" = "nobody";
                "map to guest" = "bad user";
                "fruit:aapl" = "yes";
                "vfs objects" = "catia fruit streams_xattr";
              };
              "public" = {
                "path" = "/mnt/Shares/Public";
                "browseable" = "yes";
                "read only" = "no";
                "guest ok" = "yes";
                "create mask" = "0644";
                "directory mask" = "0755";
                "force user" = "username";
                "force group" = "groupname";
              };
              "private" = {
                "path" = "/mnt/Shares/Private";
                "browseable" = "yes";
                "read only" = "no";
                "guest ok" = "no";
                "create mask" = "0644";
                "directory mask" = "0755";
                "force user" = "username";
                "force group" = "groupname";
              };
              "tm_share" = {
                "path" = "/mnt/Shares/tm_share";
                "valid users" = "username";
                "public" = "no";
                "writeable" = "yes";
                "force user" = "username";
                "fruit:time machine" = "yes";
              };
            };
          };
        };

        den.default = {
          locale.timeZone = "America/Los_Angeles";
          memory = {
            zramSwap = true;
            zramPercent = 50;
          };
        };

        my.login.sddm = {
          enable = true;
          preset = "default";
          extraBackgrounds = [
            winter-bg
            winter-placeholder
          ];
          themeOverrides = {
            General = {
              scale = "1.5";
              enable-animations = true;
              background-fill-mode = "fill";
              animated-background-placeholder = "${winter-placeholder.name}";
            };
            LoginScreen = {
              background = "${winter-bg.name}";
              animated-background-placeholder = "${winter-placeholder.name}";
            };
            LockScreen = {
              background = "${winter-bg.name}";
              animated-background-placeholder = "${winter-placeholder.name}";
            };
            "LoginScreen.MenuArea.Session".position = "bottom-left";
          };
        };
      };
  };
}
