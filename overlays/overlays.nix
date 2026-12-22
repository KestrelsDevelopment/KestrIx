let
    pkgsDir = ./pkgs;

    allPackagesOverlay =
        final: prev:
        let
            lib = prev.lib;

            callPackage = final.newScope (packages // { inherit myLib; });

            myLib = removeAttrs (callPackage ./lib { }) [
                "override"
                "overrideDerivation"
            ];

            nixFiles = builtins.filter (file: lib.hasSuffix ".nix" (toString file)) (
                lib.filesystem.listFilesRecursive pkgsDir
            );

            filesByName = builtins.groupBy (file: lib.removeSuffix ".nix" (baseNameOf file)) nixFiles;

            packages = builtins.mapAttrs (
                name: files:
                let
                    file = builtins.head files;
                    package = callPackage file { };
                    pname = lib.getName package;
                in
                if builtins.length files != 1 then
                    throw "Duplicate package name '${name}': ${lib.concatMapStringsSep ", " toString files}"
                else
                    assert lib.assertMsg (
                        pname == name
                    ) "${toString file} defines '${pname}', so it should be named '${pname}.nix'";
                    package
            ) filesByName;
        in
        packages;
in
{
    default = allPackagesOverlay;
}
