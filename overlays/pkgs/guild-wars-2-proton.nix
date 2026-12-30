{
    ge-proton11-17,
    myLib,
    ...
}:

myLib.mkProtonWrappedPackage {
    pname = "guild-wars-2-proton";
    version = "1.0.0";
    srcUrl = "https://account.arena.net/content/download/gw2/win/64";
    srcHash = "sha256-b/M2AMO7KQQdeLQFDguo4dWFICNteajjgjc/noB0ZTk=";
    iconUrl = "https://2arenanet2.staticwars.com/img/icons/gw2-logo.97cef240.png";
    iconHash = "sha256-yGdzVykPx6U7Hzslb4tC3F8ZbZIOwIx4Ovo97vKt8bI=";
    desktopName = "Guild Wars 2";
    installerExecutable = "gw2.exe";
    protonPkg = ge-proton11-17;
}
