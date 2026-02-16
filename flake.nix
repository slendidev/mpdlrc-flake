{
  description = "My flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    mpdlrc = {
      url = "github:eNV25/mpdlrc";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
    mpdlrc,
  }:
    flake-utils.lib.eachDefaultSystem (system: let
      pkgs = import nixpkgs { inherit system; };

      mpdlrc-pkg = pkgs.buildGoModule {
        pname = "mpdlrc";
        version = "unstable-${builtins.substring 0 8 (mpdlrc.rev or "dirty")}";

        src = mpdlrc;

        vendorHash = "sha256-OE1U3dbsp9v05aNQex3o73tY5CsvKttPsmjWHPdEeqs=";

        subPackages = [ "." ];

	env.GOWORK = "off";

        patches = [
          ./tidy.patch
        ];

        meta = with pkgs.lib; {
          description = "Lyrics fetcher for MPD";
          homepage = "https://github.com/eNV25/mpdlrc";
          license = licenses.mit; # change if needed
          mainProgram = "mpdlrc";
          platforms = platforms.all;
        };
      };
    in {
      packages = {
        mpdlrc = mpdlrc-pkg;
        default = mpdlrc-pkg;
      };
    });
}
