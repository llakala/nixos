{ types, promise, ... }:
{
  inputs = {
    nixpkgs.from = { parent }: parent.nixpkgs;
    custom.from = { parent }: parent.custom;
    kitty.from = { parent }: parent.kitty;
  };

  options = {
    desktopEntry = {
      type = types.derivation;
      default = promise (import ./desktopEntry.nix);
    };
    kittab = {
      type = types.derivation;
      default = promise (import ./kittab.nix);
    };
  };

  result = promise (
    { options, inputs, results }:
    let
      inherit (inputs.nixpkgs.pkgs) symlinkJoin;
    in
    symlinkJoin {
      name = "kittab-wrapped";
      paths = [
        options.kittab
        options.desktopEntry
        results.kitty
      ];
      meta.mainProgram = "kittab";
    }
  );
}
