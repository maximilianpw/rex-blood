# The C driver Blood calls on a Mac. It says where the libraries are, as the one in blood-cc.nix does.
{
  lib,
  writeShellScriptBin,
  clang,
  apple-sdk_15,
  libghostty-vt,
  lua5_1,
}: let
  salt = clang.suffixSalt;
  libraries = [libghostty-vt lua5_1];
  cflags = map (library: "-isystem ${lib.getDev library}/include") libraries;
  ldflags = lib.concatMap (library: ["-L${lib.getLib library}/lib" "-rpath ${lib.getLib library}/lib"]) libraries;
in
  writeShellScriptBin "clang" ''
    export DEVELOPER_DIR=${apple-sdk_15} SDKROOT=${apple-sdk_15.sdkroot} MACOSX_DEPLOYMENT_TARGET=15.0
    export NIX_CFLAGS_COMPILE_${salt}="${toString cflags} ''${NIX_CFLAGS_COMPILE_${salt}-}"
    export NIX_LDFLAGS_${salt}="${toString ldflags} ''${NIX_LDFLAGS_${salt}-}"
    exec ${clang}/bin/clang "$@"
  ''
