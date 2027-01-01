{
    callPackage,
    fetchFromGitHub,
    ...
}:

let
    version = "2.6.7";
    src = fetchFromGitHub {
        owner = "ChrisDKN";
        repo = "Amethyst-Mod-Manager";
        tag = "v${version}";
        hash = "sha256-d0Rut3SBPOJ67YXCJ3wLIeaJ8TPrDRlIUPLYrXwuSLg=";
    };
in
callPackage (src + "/nix/package.nix") { inherit version src; }
