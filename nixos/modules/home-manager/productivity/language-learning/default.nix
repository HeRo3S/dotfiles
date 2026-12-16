{ pkgs, ... }:

let
  ankiBeacon = pkgs.anki-utils.buildAnkiAddon (finalAttrs: {
    pname = "anki-beacon";
    version = "1.0.0";

    src = pkgs.fetchFromGitHub {
      owner = "bpwhelan";
      repo = "AnkiBeacon";
      tag = "v${finalAttrs.version}";
      hash = "sha256-RyGbSVhszLnP545ZttyEOh/FKTqOEqLt5bqcIM7UnfA=";
    };
  });

  kikuNoteManager = pkgs.anki-utils.buildAnkiAddon (finalAttrs: {
    pname = "kiku_note_manager";
    version = "1.1.2";

    src = pkgs.fetchFromGitHub {
      owner = "youyoumu";
      repo = "kiku";
      tag = "v2.1.0"; # The note type and add-on have separate versions.
      hash = "sha256-amQ9GCAfgXsCG+iO57N7wBYWwiFsAAxlVZKbI3aSgEI=";
    };
    sourceRoot = "${finalAttrs.src.name}/packages/addon";
  });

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
      # Native libraries needed by GSM's managed PyQt6 wheel.
      libxcb-cursor
      portaudio # Required by sounddevice for the confirmation dialog's audio preview.
      wl-clipboard
      xclip
      zstd
    ];

    # GSM's managed Python needs a CA bundle to download OCR models.
    profile = ''
      export SSL_CERT_FILE="''${SSL_CERT_FILE:-${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt}"
    '';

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
    (pkgs.anki.withAddons [
      pkgs.ankiAddons.anki-connect
      ankiBeacon
      kikuNoteManager
    ])
    gameSentenceMiner
  ];
}
