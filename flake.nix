{
  description = "Simple CLI utility for creating bootable Live USB systems";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        setch = pkgs.stdenv.mkDerivation {
          pname = "setch";
          version = "1.0.0-unstable-${self.shortRev or self.dirtyShortRev or "dirty"}";
          src = ./.;
          dontBuild = true;
          installPhase = ''
            runHook preInstall
            install -Dm755 setch $out/bin/setch
            install -Dm644 LICENSE $out/share/licenses/setch/LICENSE
            runHook postInstall
          '';
          meta = {
            description = "Simple CLI utility for creating bootable Live USB systems";
            homepage = "https://github.com/Szmelc-INC/Szmelc-Etcher";
            license = pkgs.lib.licenses.mit;
            mainProgram = "setch";
            platforms = pkgs.lib.platforms.linux;
          };
        };
        default = setch;
      });

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/setch";
        };
      });
    };
}
