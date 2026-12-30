{
    lib,
    stdenv,
    fetchurl,
    fetchzip,
    makeWrapper,
    makeDesktopItem,
    umu-launcher,
    ge-proton11-17,
    ...
}:

{
    mkProtonWrappedPackage =
        {
            pname,
            version,
            desktopName,
            desktopComment ? "",
            desktopCategories ? [ "Utility" ],
            srcUrl,
            srcHash,
            iconUrl,
            iconHash,
            protonPkg ? ge-proton11-17,
            executable ? "",
            uninstallerExecutable ? "",
        }:
        let
            src = fetchurl {
                url = srcUrl;
                hash = srcHash;
            };

            icon = fetchurl {
                url = iconUrl;
                hash = iconHash;
            };

            desktopItem = makeDesktopItem {
                name = pname;
                desktopName = desktopName;
                comment = desktopComment;
                exec = pname;
                terminal = false;
                categories = desktopCategories;
                icon = pname;
            };

            prefix = "\\$HOME/.local/share/wine-apps/${pname}";
        in
        stdenv.mkDerivation {
            inherit pname version;

            dontUnpack = true;
            nativeBuildInputs = [ makeWrapper ];

            installPhase = ''
                mkdir -p "$out/libexec" "$out/bin" "$out/share/applications" "$out/share/icons/hicolor/256x256/apps"

                cat > "$out/bin/${pname}" <<EOF
                #!${stdenv.shell}

                if [ -z "${prefix}" ]; then
                    echo "Error during setup: prefix is undefined"
                    exit 100
                fi

                if [ "\$1" = "--purge" ]; then
                    echo "Removing '${prefix}'"
                    if [ -d "${prefix}" ]; then
                        rm -rf "${prefix}" || exit 1
                    fi
                    exit 0
                fi

                export PATH="${
                    lib.makeBinPath [
                        umu-launcher
                    ]
                }:\$PATH"
                export WINEPREFIX="${prefix}"
                export PROTONPATH="${protonPkg}"
                export GAMEID=0

                if [ "\$1" = "--uninstall" ]; then
                    shift
                    if [ -z "${uninstallerExecutable}" ]; then
                        umu-run "${prefix}/${pname}-installer.exe" \$@|| exit 1
                        exit 0
                    elif ! [ -f  "${prefix}/${uninstallerExecutable}" ]; then
                        echo "Uninstaller not found at '${prefix}/${uninstallerExecutable}'. Are you sure the program is installed?"
                        exit 1
                    else
                        umu-run "${prefix}/${uninstallerExecutable}" \$@|| exit 1
                        exit 0
                    fi
                fi

                if [ "\$1" = "--install" ] || [ -z "${executable}" ] || ! [ -f "${prefix}/${executable}" ]; then
                    shift
                    mkdir -p "${prefix}"
                    cp "$out/libexec/${pname}-installer.exe" "${prefix}/${pname}-installer.exe"
                    umu-run "${prefix}/${pname}-installer.exe" \$@ || exit 1
                    exit 0
                fi

                umu-run "${prefix}/${executable}" \$@
                EOF

                chmod +x "$out/bin/${pname}"

                cp ${desktopItem}/share/applications/${pname}.desktop "$out/share/applications/"
                cp ${src} "$out/libexec/${pname}-installer.exe"
                install -m644 ${icon} "$out/share/icons/hicolor/256x256/apps/${pname}.png"
            '';

            meta = {
                description = desktopComment;
                platforms = lib.platforms.all;
            };
        };

    mkGeProtonPackage =
        { version, hash }:
        let
            src = fetchzip {
                url = "https://github.com/GloriousEggroll/proton-ge-custom/releases/download/GE-Proton${version}/GE-Proton${version}-x86_64.tar.gz";
                inherit hash;
            };
        in
        stdenv.mkDerivation {
            pname = "ge-proton${version}";
            inherit version src;

            installPhase = ''
                mkdir -p "$out"
                cp -r "${src}"/* "$out"
            '';
        };
}
