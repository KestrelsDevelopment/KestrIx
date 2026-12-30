{
    ge-proton11-17,
    myLib,
    ...
}:

myLib.mkProtonWrappedPackage rec {
    pname = "dauntlessforever-proton";
    version = "0.2.10";
    srcUrl = "https://github.com/addison2k/DauntlessForever/releases/download/v${version}/DauntlessForever-${version}-x64.exe";
    srcHash = "sha256-SdeNo24+wGgwnEEh9B99M0YOCPqZAy5Wvbjk5bfr6jc=";
    iconUrl = "https://raw.githubusercontent.com/addison2k/DauntlessForever/main/build/icon.png";
    iconHash = "sha256-U6u8q2EGIqAhUO0TTwJTx/PNeW2gzkYgnPXDRPDXxhQ=";
    desktopName = "Dauntless Forever";
    installerExecutable = "DauntlessForever-${version}-x64.exe";
    protonPkg = ge-proton11-17;
}
