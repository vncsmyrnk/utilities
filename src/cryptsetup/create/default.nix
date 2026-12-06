{
  stdenvNoCC,
  lib,
  pkgs,
}:

stdenvNoCC.mkDerivation rec {
  pname = "cryptsetup-create";
  version = "0.1.0";

  src = ./.;
  nativeBuildInputs = with pkgs; [
    installShellFiles
    makeUtilitiesWrapper
  ];

  doCheck = true;
  checkInputs = with pkgs; [
    shellcheck
  ];
  checkPhase = ''
    shellcheck ./script.sh
  '';

  installPhase = ''
    patchShebangs .
    install -Dm755 ./script.sh "$out/bin/${pname}"
    wrapProgram "$out/bin/${pname}" \
      --run 'export DATA_PATH="''${CONFIG_PATH:-$HOME/.local/share/utilities/cryptsetup}"' \
      --set UTILITIES_SCRIPT_NAME ${pname} \
      --set PATH ${
        lib.makeBinPath [
          pkgs.cryptsetup
          pkgs.coreutils
          pkgs.util-linux
          pkgs.sudo
          pkgs.e2fsprogs
        ]
      }
  '';
}
