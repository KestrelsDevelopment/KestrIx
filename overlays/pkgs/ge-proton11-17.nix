{ stdenv, fetchzip, ... }:

let
    src = fetchzip {
        url = "https://github.com/GloriousEggroll/proton-ge-custom/releases/download/GE-Proton11-17/GE-Proton11-17-x86_64.tar.gz";
        hash = "sha256-dZQ1aV2tC5OD0Z/6HrctckTeWTXYP1h3fPy2Hhj1IzE=";
    };
in
stdenv.mkDerivation {
    inherit src;
    pname = "ge-proton11-17";
    version = "17";

    installPhase = ''
        mkdir -p "$out"
        cp -r "${src}"/* "$out"
    '';
}
