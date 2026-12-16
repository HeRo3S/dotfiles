{ pkgs, ... }:

let
  gameSentenceMiner = pkgs.appimageTools.wrapType2 (finalAttrs: {
    pname = "gamesentenceminer";
    version = "2026.11.0";

    src = pkgs.fetchurl {
      url = "https://github.com/bpwhelan/GameSentenceMiner/releases/download/v${finalAttrs.version}/GameSentenceMiner-${finalAttrs.version}.AppImage";
      hash = "sha256-Vr3FHyxeDaX1TGClT8ohbvUI+vKLsyKb+RWNPmO0OsE=";
    };

    extraPkgs = pkgs: with pkgs; [
      ffmpeg-full
      libevdev
      wl-clipboard
      xclip
    ];

    extraInstallCommands = ''
      install -Dm444 ${finalAttrs.contents}/com.beangate.gamesentenceminer.desktop \
        "$out/share/applications/com.beangate.gamesentenceminer.desktop"
      install -Dm444 ${finalAttrs.contents}/.DirIcon \
        "$out/share/icons/hicolor/1024x1024/apps/com.beangate.gamesentenceminer.png"
      substituteInPlace "$out/share/applications/com.beangate.gamesentenceminer.desktop" \
        --replace-fail 'Exec=AppRun --no-sandbox' 'Exec=gamesentenceminer'
    '';

    meta.mainProgram = "gamesentenceminer";
  });
in
{
  home.packages = [
    (pkgs.anki.withAddons [ pkgs.ankiAddons.anki-connect ])
    gameSentenceMiner
  ];
}
