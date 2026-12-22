{
    callPackage,
    fetchFromGitHub,
    ...
}:

let
    version = "2.6.6";
    src = fetchFromGitHub {
        owner = "ChrisDKN";
        repo = "Amethyst-Mod-Manager";
        tag = "v${version}";
        hash = "sha256-YuXr2qsG0dYBf2DEjYdnaPs+yRWhWpjppPYI1DUvVjA=";
    };
in
callPackage (src + "/nix/package.nix") { inherit version src; }
