{
  stdenv,
  blood,
  blood-cc,
}:
stdenv.mkDerivation {
  pname = "bterm";
  inherit (blood) version src;

  postPatch = ''
    echo 'Workspace { members: ["std", "pkg/**", "apps/bterm"] }' > workspace.blood
  '';

  strictDeps = true;
  nativeBuildInputs = [
    blood-cc
    blood
  ];
  env.BLOOD_CC = "${blood-cc}/bin/clang";

  buildPhase = ''
    runHook preBuild
    export HOME=$TMPDIR BLOOD_JOBS=$NIX_BUILD_CORES BLOOD_THREADS=$NIX_BUILD_CORES
    blood build bterm.main -o bterm
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 bterm -t $out/bin
    runHook postInstall
  '';

  meta.mainProgram = "bterm";
}
