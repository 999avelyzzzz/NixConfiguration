{ pkgs, ... }:

let
  user = "denis";
  nixpkgsSdl2 = pkgs.fetchFromGitHub {
    owner = "NixOS";
    repo = "nixpkgs";
    rev = "50ab793786d9de88ee30ec4e4c24fb4236fc2674";
    hash = "sha256-/bVBlRpECLVzjV19t5KMdMFWSwKLtb5RyXdjz3LJT+g=";
  };
  sdl2 = (import nixpkgsSdl2 { system = pkgs.stdenv.hostPlatform.system; }).SDL2;
in
{
  environment.systemPackages = [ pkgs.epic-games-launcher ];

  system.activationScripts.epicProtonFix = {
    deps = [ ];
    text = ''
      for d in /home/${user}/.local/share/com.epicgames.eglv2/compat/runtime/GE-Proton*/files/lib/x86_64-linux-gnu; do
        [ -d "$d" ] || continue
        ln -sf ${sdl2}/lib/libSDL2-2.0.so.0 "$d/libSDL2-2.0.so.0"
        ln -sf ${pkgs.udev}/lib/libudev.so.1 "$d/libudev.so.1"
        echo "epic-games.nix: sistemato $d"
      done
    '';
  };
}

