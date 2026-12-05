{ inputs, ... }: {
  perSystem =
    { lib, pkgs, ... }:
    let
      noctaliaCfg = builtins.fromJSON (builtins.readFile ./noctalia.json);
    in
    {
      packages = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        myNoctalia = inputs.wrapper-modules.wrappers.noctalia.wrap {
          inherit pkgs;
          inherit (noctaliaCfg) settings;
        };
      };
    };
}
