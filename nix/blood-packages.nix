{
  runCommand,
  wayland-protocols,
  wayland-scanner,
  blood,
}:
runCommand "blood-packages-${blood.version}" { nativeBuildInputs = [ wayland-scanner ]; } ''
  mkdir $out
  cp -R --no-preserve=mode ${blood.src}/{std,pkg} $out
  cd $out
  for patch in ${../patches}/*.patch; do
    patch -p1 --fuzz=0 --no-backup-if-mismatch < "$patch"
  done

  # The C code of the Wayland protocols that the patches use.
  cd pkg/ui/linux/third_party
  for protocol in \
    stable/viewporter/viewporter \
    staging/cursor-shape/cursor-shape-v1 \
    staging/fractional-scale/fractional-scale-v1 \
    staging/xdg-activation/xdg-activation-v1 \
    unstable/primary-selection/primary-selection-unstable-v1 \
    unstable/text-input/text-input-unstable-v3
  do
    xml=${wayland-protocols}/share/wayland-protocols/$protocol.xml
    wayland-scanner client-header "$xml" "''${protocol##*/}-client-protocol.h"
    wayland-scanner private-code "$xml" "''${protocol##*/}-protocol.c"
  done
''
