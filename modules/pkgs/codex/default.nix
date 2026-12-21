# Prebuilt codex binary, newer than nixpkgs' source build. Needed for
# GPT-5.6 model support.
{
  lib,
  stdenvNoCC,
  fetchurl,
}:

let
  version = "0.177.1";

  target = {
    x86_64-linux = "x86_64-unknown-linux-musl";
    aarch64-linux = "aarch64-unknown-linux-musl";
  }.${stdenvNoCC.hostPlatform.system};

  hash = {
    x86_64-linux = "sha256-rd3aVOSGpB44twB3HUuw2hodUcx3orV9vQ6/sI8Gq/M=";
    aarch64-linux = "sha256-BST1HEqKcK99NLIz/mN/t2YoO2qpgD9z1Nm78NjN4wU=";
  }.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation {
  pname = "codex";
  inherit version;

  # The complete package (codex-package.json, bin/, codex-path/,
  # codex-resources/). codex locates it from the canonical path of its own
  # executable (<pkg>/bin/codex) and copies it into
  # $CODEX_HOME/packages/app-server-daemon to run its background daemon;
  # without it, codex fails with "this CLI has no complete local package".
  src = fetchurl {
    url = "https://github.com/openai/codex/releases/download/rust-v${version}/codex-package-${target}.tar.gz";
    inherit hash;
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/libexec/codex $out/bin
    tar -xzf $src -C $out/libexec/codex
    ln -s ../libexec/codex/bin/codex $out/bin/codex
    runHook postInstall
  '';

  # The daemon install requires the package's bin/codex to be byte-identical
  # to the running executable, so leave every file exactly as shipped.
  dontFixup = true;

  meta = {
    description = "OpenAI Codex CLI";
    homepage = "https://github.com/openai/codex";
    license = lib.licenses.asl20;
    mainProgram = "codex";
    platforms = [ "x86_64-linux" "aarch64-linux" ];
  };
}
