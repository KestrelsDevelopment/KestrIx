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
            installerExecutable ? "${pname}-installer.exe",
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

                if ! [ -f "${prefix}/${installerExecutable}" ]; then
                    install -m644 "$out/libexec/${installerExecutable}" "${prefix}/${installerExecutable}"
                fi

                if [ "\$1" = "--uninstall" ]; then
                    shift
                    if [ -z "${uninstallerExecutable}" ]; then
                        umu-run "${prefix}/${installerExecutable}" \$@|| exit 1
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
                    umu-run "${prefix}/${installerExecutable}" \$@ || exit 1
                    exit 0
                fi

                umu-run "${prefix}/${executable}" \$@
                EOF

                chmod +x "$out/bin/${pname}"

                install -m644 ${desktopItem}/share/applications/${pname}.desktop "$out/share/applications/"
                install -m644 ${src} "$out/libexec/${installerExecutable}"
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
