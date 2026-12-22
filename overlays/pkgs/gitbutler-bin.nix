{
    fetchzip,
    appimageTools,
    copyDesktopItems,
    makeDesktopItem,
    ...
}:

let
    pname = "gitbutler-bin";
    version = "0.23.7";
    revision = "3413";

    srcArchive = fetchzip {
        url = "https://releases.gitbutler.com/releases/release/${version}-${revision}/linux/x86_64/GitButler_${version}_amd64.AppImage.tar.gz";
        sha256 = "sha256-YTskZ2stD4CBTT7aPgXhsZ8ztvQtJnqqOkQ4oZwKFQM=";
    };

    src = "${srcArchive}/GitButler_${version}_amd64.AppImage";
in
appimageTools.wrapType2 {
    inherit pname src;

    version = "${version}-${revision}";

    nativeBuildInputs = [
        copyDesktopItems
    ];

    desktopItems = [
        (makeDesktopItem {
            name = "GitButler";
            exec = "gitbutler-bin %U";
            icon = "gitbutler";
            desktopName = "GitButler";
            comment = "Git client";
            categories = [ "Utility" ];
            startupWMClass = "gitbutler";
        })
    ];

    extraInstallCommands = ''
        copyDesktopItems

        install -m 444 -D ${../assets/gitbutler.svg} $out/share/icons/hicolor/512x512/apps/gitbutler.svg
    '';
}
