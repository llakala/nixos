{
  sources ? import ../other/npins,
  pkgs ? import sources.nixpkgs { config.allowUnfree = true; },
  myLib ? import ../other/myLib/default.nix { inherit pkgs; },
  packages ? import ../packages/default.nix { inherit sources pkgs myLib; },
}:

let
  adios = import sources.adios;
  # adios = import ~/Documents/repos/adios;
  adios-wrappers = import sources.adios-wrappers { inherit adios; };
  # adios-wrappers = import ~/Documents/projects/adios-wrappers { inherit adios; };

  root = {
    modules = adios.lib.inject [
      adios-wrappers
      (adios.lib.importModules { directory = ./.; })
      {
        nixpkgs = {
          options.pkgs.default = pkgs;
        };
        custom = {
          options.myLib.default = myLib;
          options.packages.default = packages;
        };
      }
    ];
  };
in
(adios.eval root).modules
