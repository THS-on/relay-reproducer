{
  stdenv,
  symlinkJoin,
  kernel,
  pkgs,
}:
let
  module = stdenv.mkDerivation {
    pname = "relay-repro-module";
    version = "0.1";

    src = ./mod;

    nativeBuildInputs = kernel.moduleBuildDependencies;

    buildPhase = ''
      runHook preBuild
      make -C "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build" M=$(pwd) modules
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      install -Dm644 relay_repro.ko \
        $out/lib/modules/${kernel.modDirVersion}/extra/relay_repro.ko
      runHook postInstall
    '';

    meta.description = "Kernel module";
  };

  client = stdenv.mkDerivation {
    pname = "relay-repro-client";
    version = "0.1";

    src = ./client;

    buildPhase = ''
      runHook preBuild
      $CC -O2 -Wall -Wextra -std=c11 -o relay_repro_client relay_repro_client.c
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      install -Dm755 relay_repro_client $out/bin/relay_repro_client
      runHook postInstall
    '';

    meta.description = "Client";
  };

in
symlinkJoin {
  name = "relay-repro";
  paths = [
    module
    client
  ];
  meta.description = "Reproducer for relay race condition";
}
