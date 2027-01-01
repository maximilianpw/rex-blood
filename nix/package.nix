{
  lib,
  stdenv,
  unzip,
  blood,
  blood-cc,
  blood-packages,
  copyDesktopItems,
  inter,
  libicns,
  librsvg,
  lua5_1,
  makeDesktopItem,
  maple-mono,
  rcodesign,
  sound-theme-freedesktop,
  versionCheckHook,
  vorbis-tools,
}: let
  inherit (stdenv.hostPlatform) isDarwin;
  # The names are in rex/app/window/requests.blood.
  sounds = "bell complete dialog-information dialog-warning message";
  sounds-from = "${sound-theme-freedesktop}/share/sounds/freedesktop/stereo";

  # rex-blood looks in these places for the fonts of its window and of terminals, and for sounds.
  install-for-linux = ''
    install -Dm755 rex-blood -t $out/bin
    install -Dm644 ${./rex-blood.svg} $out/share/icons/hicolor/scalable/apps/rex-blood.svg
    install -Dm644 ${inter}/share/fonts/truetype/InterVariable.ttf -t $out/share/rex-blood/fonts
    ln -s ${maple-mono.NF}/share/fonts/truetype $out/share/rex-blood/fonts/maple-mono
    for sound in ${sounds}; do
      install -Dm644 ${sounds-from}/$sound.oga -t $out/share/rex-blood/sounds
    done
    install -Dm644 pkg/ui/linux/third_party/*-protocol.c -t $out/share/licenses/rex-blood/wayland-protocols
  '';
  # The app is whole without the Nix store, because a signature doesn't allow links that lead out of it.
  install-for-mac = ''
    app=$out/Applications/rex-blood.app/Contents
    install -Dm755 rex-blood -t $app/MacOS
    substitute ${./Info.plist} Info.plist --subst-var version
    install -Dm644 Info.plist -t $app
    install -Dm644 ${inter}/share/fonts/truetype/InterVariable.ttf -t $app/Resources/fonts
    install -Dm644 ${maple-mono.NF}/share/fonts/truetype/*.ttf -t $app/Resources/fonts
    mkdir $app/Resources/sounds
    for sound in ${sounds}; do
      oggdec -Q -o $app/Resources/sounds/$sound.wav ${sounds-from}/$sound.oga
    done
    for size in 16 32 128 256 512 1024; do
      rsvg-convert -w $size -h $size ${./rex-blood.svg} -o icon-$size.png
    done
    png2icns $app/Resources/rex-blood.icns icon-*.png

    # macOS finds the app around the program by its path, which a link would hide.
    mkdir -p $out/bin
    printf '#!/bin/sh\nexec "%s" "$@"\n' $app/MacOS/rex-blood > $out/bin/rex-blood
    chmod +x $out/bin/rex-blood
  '';
in
  stdenv.mkDerivation {
    pname = "rex-blood";
    version = "0.2.1";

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
    nativeBuildInputs =
      [
        blood-cc
        blood
        unzip
      ]
      ++ lib.optionals (!isDarwin) [copyDesktopItems]
      ++ lib.optionals isDarwin [
        libicns
        librsvg
        rcodesign
        vorbis-tools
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
        ${
        if isDarwin
        then install-for-mac
        else install-for-linux
      }
        licenses=$out/share/licenses/rex-blood
      mkdir -p $licenses/{maple-mono,sound-theme-freedesktop,lua}
        install -Dm644 LICENSE THIRD-PARTY-NOTICES.md -t $licenses
        install -Dm644 ${blood.src}/{LICENSE,THIRD-PARTY-NOTICES.md,UNICODE-LICENSE.txt} -t $licenses/blood
          install -Dm644 ${inter.src}/LICENSE.txt $licenses/inter/LICENSE.txt
        unzip -p ${maple-mono.NF.src} LICENSE.txt > $licenses/maple-mono/LICENSE.txt
        tar -xOf ${sound-theme-freedesktop.src} sound-theme-freedesktop-${sound-theme-freedesktop.version}/CREDITS > $licenses/sound-theme-freedesktop/CREDITS
        tar -xOf ${lua5_1.src} lua-${lua5_1.version}/COPYRIGHT > $licenses/lua/COPYRIGHT
        find rex -name NOTICE.md -exec install -Dm644 {} $licenses/{} \;
        runHook postInstall
    '';

    # Last, because it covers every file of the app. macOS shows no notifications of an app without a signature.
    postFixup = lib.optionalString isDarwin ''
      rcodesign sign $out/Applications/rex-blood.app
    '';

    desktopItems = lib.optionals (!isDarwin) [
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
      platforms = ["x86_64-linux" "aarch64-darwin"];
    };
  }
