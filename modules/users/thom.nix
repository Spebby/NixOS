{ __findFile, ... }: {
  den.aspects.thom = {
    includes = [
      <den/primary-user>
      <my/batteries/privileged-user>
      <my/apps/profiles/common-use>
      <my/apps/profiles/dev/all>
      <my/apps/profiles/art/modelling>
      <my/apps/profiles/theming>
      <my/apps/profiles/desktop-utils>
      <my/apps/profiles/gaming/all>
      <my/apps/profiles/fun>

      <my/apps/creative/core>
      <my/apps/media/core>
      <my/apps/cli/utility>

      <my/apps/productivity/core>
      <my/apps/productivity/writing>
    ];

    nixos = {
      users.users.thom = {
        isNormalUser = true;
        home = "/home/thom";
        icon = ../../assets/icons/thom.png;
      };

      nixpkgs.overlays = [
        (self: super: {
          openldap = super.openldap.overrideAttrs (_: {
            doCheck = false;
          });
        })
      ];
    };

    homeManager =
      {
        lib,
        config,
        pkgs,
        host,
        ...
      }:
      {
        my.apps._ = {
          git = {
            userName = "Thom";
            userEmail = "thommott@proton.me";
            lazygit.enable = true;
            signing.key =
              {
                fio = "~/.ssh/fio.pub";
                rosso = "~/.ssh/rosso.pub";
              }
              .${host.name} or "~/.ssh/ed25519.pub";
          };

          productivity.core = {
            includeCoreTools = true;
          };

          creative.core = {
            includeAudio = true;
            includeVideo = false;
          };

          dev._.tooling = {
            includeBuildDocs = true;
            includeAiTools.enable = true;
          };

          voip = {
            discord = {
              enable = true;
              canary = false;
            };
            webcord.enable = false;
            fluxer.enable = true;
            useCustomClients = true;
          };

          editors._.zed = {
            settings = {
              ai = false;
              vim_mode = true;
            };
          };

          godot = {
            enable = false;
          };

          media.core = {
            includeMusicClients = true;
          };

          shell.tui = {
            yazi.enable = true;
            zathura.enable = true;
          };
        };

        home = {
          packages = with pkgs; [
            hytale-launcher
            pixelsort
            pixelsort-cli
          ];
          sessionVariables = {
            TERMINAL = "kitty";
            EDITOR = lib.mkForce "nvim";
          };
          file = {
            # GPG Signing for Git
            "${config.home.homeDirectory}/.ssh/allowed_signers".text =
              "* ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOJHJvth1usDlafKm6M61C8nTy+YgVe7uizcFmqXqp3A thommott@proton.me";

            # Distrobox Config
            ".config/distrobox/distrobox.conf".text = ''
              # List of environment variables to pass from host to container
              container_envvars="DISPLAY WAYLAND_DISPLAY XAUTHORITY"

              # Optional: Also pass these common GUI variables
              container_envvars+=" QT_QPA_PLATFORM GDK_BACKEND CLUTTER_BACKEND"

              # If using Flatpak or other special cases
              container_envvars+=" DBUS_SESSION_BUS_ADDRESS"
            '';
          };
        };
      };
  };
}
