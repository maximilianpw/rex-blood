{
  lib,
  stdenv,
  blood,
  blood-cc,
  blood-packages,
  copyDesktopItems,
  makeDesktopItem,
  versionCheckHook,
}:
stdenv.mkDerivation {
  pname = "rex-blood";
  version = "0.1.0";

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../LICENSE
      ../THIRD-PARTY-NOTICES.md
      # Tests compare the settings in here with the code.
      ../docs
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

    licenses=$out/share/licenses/rex-blood
    install -Dm644 LICENSE THIRD-PARTY-NOTICES.md -t $licenses
    install -Dm644 ${blood.src}/{LICENSE,THIRD-PARTY-NOTICES.md,UNICODE-LICENSE.txt} -t $licenses/blood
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
      # X11 takes it from the program's file name, Wayland from the title the window opens with.
      startupWMClass = "rex-blood";
      categories = [
        "System"
        "TerminalEmulator"
      ];
    })
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Unofficial desktop client for the Rex terminal multiplexer";
    license = lib.licenses.mit;
    mainProgram = "rex-blood";
    platforms = [ "x86_64-linux" ];
  };
}
