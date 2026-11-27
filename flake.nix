{
  description = "Find orphaned Markdown documents";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";

  outputs =
    { self, nixpkgs }:
    let
      lib = nixpkgs.lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          md-orphans = pkgs.buildGoModule {
            pname = "md-orphans";
            version = "0.1.0";
            src = ./.;
            vendorHash = "sha256-Ks62W1VQp16B0PiGtBhzcO953s9xkHw1YiRhdfywenM=";
            nativeCheckInputs = [ pkgs.git ];
            ldflags = [
              "-s"
              "-w"
            ];
            meta = with lib; {
              description = "Find orphaned Markdown documents using Goldmark AST parsing";
              homepage = "https://github.com/denismaciel/md-orphans";
              license = licenses.mit;
              mainProgram = "md-orphans";
              platforms = platforms.unix;
            };
          };
        in
        {
          inherit md-orphans;
          default = md-orphans;
        }
      );

      apps = forAllSystems (system: {
        md-orphans = {
          type = "app";
          program = "${self.packages.${system}.md-orphans}/bin/md-orphans";
        };
        default = self.apps.${system}.md-orphans;
      });

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              git
              go
              gopls
              gotools
            ];
          };
        }
      );
    };
}
