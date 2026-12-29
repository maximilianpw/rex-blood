{
  writeShellApplication,
  coreutils,
  blood,
  blood-packages,
}:
writeShellApplication {
  name = "vendor-blood";
  # The cp of a Mac has no --no-preserve.
  runtimeInputs = [coreutils];
  text = ''
    if [ ! -f workspace.blood ] || [ ! -d rex ]; then
      echo "This isn't the top of a rex-blood checkout: workspace.blood or rex/ is missing. Nothing was changed." >&2
      exit 1
    fi
    mkdir -p .build
    new=$(mktemp -d .build/vendor.XXXXXX)
    trap 'rm -rf "$new"' EXIT
    cp -R --no-preserve=mode ${blood-packages}/{std,pkg} "$new"
    rm -rf std pkg
    mv "$new"/{std,pkg} .
    echo "std/ and pkg/ are now copies of Blood ${blood.version} with patches/ applied."
  '';
}
