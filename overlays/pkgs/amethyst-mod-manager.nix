{
    callPackage,
    fetchFromGitHub,
    ...
}:

let
    version = "2.6.5";
    src = fetchFromGitHub {
        owner = "ChrisDKN";
        repo = "Amethyst-Mod-Manager";
        tag = "v${version}";
        hash = "sha256-lSDqMeDeZipIyacO2iGoZQbIUF0R/1hwsZuoc5YuoKg=";
    };
in
callPackage (src + "/nix/package.nix") { inherit version src; }
