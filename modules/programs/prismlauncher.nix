{ pkgs, ... }:

let
  # shrinks closure, since by default, this includes other jdks
  myPrism = pkgs.prismlauncher.override {
    jdks = [
      pkgs.jdk25
      pkgs.jdk21
    ];
  };
in
{
  environment.systemPackages = [ myPrism ];
}
