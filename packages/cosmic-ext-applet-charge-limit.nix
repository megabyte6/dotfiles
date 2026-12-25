{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  just,
  libcosmicAppHook,
}:
rustPlatform.buildRustPackage {
  pname = "cosmic-ext-applet-charge-limit";
  version = "0.1.0-unstable-2026-12-05";

  src = fetchFromGitHub {
    owner = "d1ego77";
    repo = "cosmic-ext-applet-charge-limit";
    rev = "00f8873c7abe068be76702ba62fecbc63ad02924";
    hash = "sha256-aepduMTejp0s83657dt9ixzTaVg+/ALx8bpYidCYpLI=";
  };

  cargoHash = "sha256-PFuDdTR6r6uxkK4B0+Cuna8XwxkWVMjdKFf/2dPo7r0=";

  nativeBuildInputs = [just libcosmicAppHook];

  # Let cargo build and test; only use the justfile to install.
  dontUseJustBuild = true;
  dontUseJustCheck = true;
  justFlags = [
    "--set"
    "prefix"
    (placeholder "out")
    "--set"
    "targetdir"
    "target/${stdenv.hostPlatform.rust.cargoShortTarget}"
  ];

  meta = {
    description = "COSMIC panel applet to toggle the UPower battery charge limit";
    homepage = "https://github.com/d1ego77/cosmic-ext-applet-charge-limit";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "cosmic-ext-applet-charge-limit";
  };
}
