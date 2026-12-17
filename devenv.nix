{ pkgs, lib, ... }:

let
  trunk = pkgs.trunk.overrideAttrs (old: rec {
    version = "0.22.2";
    patches = [ ];
    doCheck = false;
    src = pkgs.fetchFromGitHub {
      owner = "trunk-rs";
      repo = "trunk";
      rev = "v${version}";
      hash = "sha256-gQaUAY3A8LSIMjhO+9ch8yrswxkl+NqUrjeLekDR1ec=";
    };
    cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
      inherit src;
      hash = "sha256-VkRN5kUQODutEu8uS495lLu5o5KlIaP6ATpA1/ugI0w=";
    };
  });
in
{
  packages = [
    trunk
    pkgs.tailwindcss_4
  ];

  languages.rust = {
    enable = true;
    channel = "nightly";
    targets = [ "wasm32-unknown-unknown" ];
    components = [ "rustc" "cargo" "clippy" "rustfmt" "rust-analyzer" ];
  };

  processes.serve.exec = "trunk serve";
}
