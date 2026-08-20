{
  description = "pi-web — web UI for the Pi Coding Agent";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/b5aa0fbd538984f6e3d201be0005b4463d8b09f8"; # match nixos-server-config's nixpkgs-unstable
  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      version = "1.202608.1+nix1";
      package = pkgs.buildNpmPackage {
        pname = "pi-web";
        inherit version;
        src = self;
        npmDepsHash = "sha256-HVR3oql6sU364v3O73cOz3QjdZbOl/aqN7a67T+xkpw=";
        npmDepsFetcherVersion = 2; # v1 cache-key mismatch on nested dev deps (ENOTCACHED)
        nativeBuildInputs = [ pkgs.python3 ]; # node-pty node-gyp build
        npmBuildScript = "build"; # npm run clean && tsc && build:plugin-api && build:plugins && vite build
        meta = {
          description = "Web UI for Pi Coding Agent";
          homepage = "https://pi-web.dev/";
          license = pkgs.lib.licenses.mit;
          mainProgram = "pi-web";
        };
      };
    in
    {
      packages.${system}.default = package;

      # Home-manager module: enables the two user services (session daemon +
      # web server) declaratively. Consume with:
      #   modules = [ inputs.pi-web.homeManagerModules.default
      #               { services.pi-web.enable = true; } ];
      homeManagerModules.default = import ./modules/home-manager.nix package;
    };
}