# The C driver Blood calls. Its own text says where the libraries are, because Blood drops CPATH, doesn't
# accept store paths in package.blood, and keeps using a cached object when only an environment variable
# changed: pkg/ui built once without these headers would stay a library without windows.
{
  lib,
  runCommand,
  writeShellScript,
  blood,
  llvmPackages,
  libghostty-vt,
  lua5_1,
  wayland,
  libxkbcommon,
  libxcb,
  wgpu-native,
  harfbuzz,
  fontconfig,
  freetype,
  dbus,
  vulkan-loader,
}: let
  # With its own linker wrapper, which gives a program the rpath of every library it links.
  clang = llvmPackages.clang.override {inherit (llvmPackages) bintools;};
  salt = clang.suffixSalt;
  libraries = [
    libghostty-vt
    lua5_1
    wayland
    libxkbcommon
    libxcb
    wgpu-native
    harfbuzz
    fontconfig
    freetype
    dbus
    vulkan-loader
  ];
  includes =
    map (library: "${lib.getDev library}/include") libraries
    ++ [
      "${lib.getDev freetype}/include/freetype2"
      "${lib.getDev harfbuzz}/include/harfbuzz"
      "${lib.getDev dbus}/include/dbus-1.0"
      "${lib.getLib dbus}/lib/dbus-1.0/include"
    ];
  cflags = map (dir: "-isystem ${dir}") includes;
  # wgpu-native opens libvulkan with dlopen, which looks at wgpu-native's own rpath only. It finds the
  # library when the program has loaded it already.
  ldflags = map (library: "-L${lib.getLib library}/lib") libraries ++ ["--no-as-needed -lvulkan"];
  driver = writeShellScript "clang" ''
    export NIX_CFLAGS_COMPILE_${salt}="${toString cflags} ''${NIX_CFLAGS_COMPILE_${salt}-}"
    export NIX_LDFLAGS_${salt}="${toString ldflags} ''${NIX_LDFLAGS_${salt}-}"
    exec ${clang}/bin/clang "$@"
  '';
in
  runCommand "blood-cc" {} ''
    install -Dm755 ${driver} $out/bin/clang
    ln -s ${clang.bintools}/bin/ld.lld $out/bin/ld.lld

    # pkg/ui leaves out whatever it finds no header for, and doesn't say so before it runs.
    echo '_Static_assert(UI_LINUX_HAS_SHELL && UI_LINUX_HAS_WAYLAND_PROTO && UI_LINUX_HAS_WGPU
      && UI_LINUX_HAS_TEXT && UI_LINUX_HAS_ATSPI, "pkg/ui found no header for a library");' |
      $out/bin/clang -include ${blood.src}/pkg/ui/linux/ui_linux.h -c -o /dev/null -xc -
  ''
