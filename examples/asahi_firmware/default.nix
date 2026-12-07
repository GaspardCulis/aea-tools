{pkgs ? import <nixpkgs> {}}: let
  extractor = pkgs.rustPlatform.buildRustPackage {
    pname = "asahi-firmware-extractor";
    version = "0.1.0";
    src = ../../.;
    nativeBuildInputs = [pkgs.pkg-config];
    buildInputs = [pkgs.zstd];
    buildAndTestSubdir = "examples/asahi_firmware";
    cargoLock = {
      lockFile = ../../Cargo.lock;
      outputHashes = {
        "exhume_apfs-0.1.1" = "sha256-T5Xut8iHvyxesl7Mbqy9lEms+O9iOX5tT3CPj/2L8G4=";
      };
    };
  };
in
  pkgs.stdenv.mkDerivation {
    name = "asahi-extracted-firmware";

    outputHashMode = "recursive";
    outputHashAlgo = "sha256";
    outputHash = "sha256-ePI8oxTOacBCLLa9dX4pAjc1X9JpsO9jWFEJz8Oy9wA=";

    nativeBuildInputs = [
      extractor
      pkgs.cacert
      pkgs.asahi-fwextract
    ];

    SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";

    phases = ["installPhase"];
    installPhase = ''
      mkdir -p tmp
      ${extractor}/bin/asahi_firmware tmp

      mkdir -p $out
      asahi-fwextract tmp "$out"
    '';
  }
