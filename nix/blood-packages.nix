{
  lib,
  runCommand,
  blood,
}:
runCommand "blood-packages-${blood.version}" { } ''
  mkdir $out
  cp -R --no-preserve=mode ${blood.src}/{std,pkg} $out
  cd $out
  for patch in ${lib.fileset.toSource { root = ../patches; fileset = ../patches; }}/*.patch; do
    patch -p1 --fuzz=0 --no-backup-if-mismatch < "$patch"
  done
''
