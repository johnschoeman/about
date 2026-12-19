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
    pkgs.typst
    pkgs.nodejs
  ];

  languages.rust = {
    enable = true;
    channel = "nightly";
    targets = [ "wasm32-unknown-unknown" ];
    components = [ "rustc" "cargo" "clippy" "rustfmt" "rust-analyzer" ];
  };

  scripts.resume-build.exec = ''
    typst compile --creation-timestamp 0 resume/resume.typ public/resume.pdf
  '';

  scripts.resume-check.exec = ''
    tmp=$(mktemp --suffix=.pdf)
    typst compile --creation-timestamp 0 resume/resume.typ "$tmp"
    if ! cmp -s "$tmp" public/resume.pdf; then
      echo "public/resume.pdf is missing or stale. Run: devenv shell -- resume-build" >&2
      rm -f "$tmp"
      exit 1
    fi
    rm -f "$tmp"
    echo "resume.pdf up to date"
  '';

  scripts.lighthouse.exec = "bash scripts/lighthouse.sh \"$@\"";

  processes.serve.exec = "trunk serve";
}
