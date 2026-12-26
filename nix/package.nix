{
  lib,
  stdenv,
  unzip,
  blood,
  blood-cc,
  blood-packages,
  copyDesktopItems,
  inter,
  lua5_1,
  makeDesktopItem,
  maple-mono,
  sound-theme-freedesktop,
  versionCheckHook,
}:
stdenv.mkDerivation {
  pname = "rex-blood";
  version = "0.1.1";

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../LICENSE
      ../THIRD-PARTY-NOTICES.md
      ../blood-lint.json
      # Tests compare these with the code.
      ../docs/config.md
      ../docs/examples
      ../docs/shortcuts.md
      ../rex
      ../workspace.blood
    ];
  };
  postUnpack = "cp -R --no-preserve=mode ${blood-packages}/{std,pkg} $sourceRoot/";

  strictDeps = true;
  nativeBuildInputs = [
    blood-cc
    blood
    copyDesktopItems
    unzip
  ];
  env.BLOOD_CC = "${blood-cc}/bin/clang";

  configurePhase = ''
    runHook preConfigure
    export HOME=$TMPDIR BLOOD_JOBS=$NIX_BUILD_CORES BLOOD_THREADS=$NIX_BUILD_CORES
    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild
    blood build rex.app.main -o rex-blood
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 rex-blood -t $out/bin
    install -Dm644 ${./rex-blood.svg} $out/share/icons/hicolor/scalable/apps/rex-blood.svg

    # rex-blood looks here for the fonts of its window and of terminals.
    install -Dm644 ${inter}/share/fonts/truetype/InterVariable.ttf -t $out/share/rex-blood/fonts
    ln -s ${maple-mono.NF}/share/fonts/truetype $out/share/rex-blood/fonts/maple-mono

    # The names are in rex/app/window/requests.blood.
    for sound in bell complete dialog-information dialog-warning message; do
      install -Dm644 ${sound-theme-freedesktop}/share/sounds/freedesktop/stereo/$sound.oga -t $out/share/rex-blood/sounds
    done

    licenses=$out/share/licenses/rex-blood
    install -Dm644 LICENSE THIRD-PARTY-NOTICES.md -t $licenses
    install -Dm644 ${blood.src}/{LICENSE,THIRD-PARTY-NOTICES.md,UNICODE-LICENSE.txt} -t $licenses/blood
    install -Dm644 pkg/ui/linux/third_party/*-protocol.c -t $licenses/wayland-protocols
    install -Dm644 ${inter.src}/LICENSE.txt $licenses/inter/LICENSE.txt
    unzip -p ${maple-mono.NF.src} LICENSE.txt | install -Dm644 /dev/stdin $licenses/maple-mono/LICENSE.txt
    tar -xOf ${sound-theme-freedesktop.src} sound-theme-freedesktop-${sound-theme-freedesktop.version}/CREDITS | install -Dm644 /dev/stdin $licenses/sound-theme-freedesktop/CREDITS
    tar -xOf ${lua5_1.src} lua-${lua5_1.version}/COPYRIGHT | install -Dm644 /dev/stdin $licenses/lua/COPYRIGHT
    find rex -name NOTICE.md -exec install -Dm644 {} $licenses/{} \;
    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "rex-blood";
      desktopName = "rex-blood";
      genericName = "Terminal";
      comment = "Unofficial client for the Rex terminal multiplexer";
      exec = "rex-blood";
      terminal = false;
      icon = "rex-blood";
      startupWMClass = "rex-blood";
      categories = [
        "System"
        "TerminalEmulator"
      ];
    })
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [versionCheckHook];

  meta = {
    description = "Unofficial desktop client for the Rex terminal multiplexer";
    license = lib.licenses.mit;
    mainProgram = "rex-blood";
    platforms = ["x86_64-linux"];
  };
}
