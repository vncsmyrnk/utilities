{
  stdenvNoCC,
  lib,
  pkgs,
}:

stdenvNoCC.mkDerivation rec {
  pname = "git-clone-set";
  version = "0.1.1";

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
      --set UTILITIES_SCRIPT_NAME ${pname} \
      --set PATH ${
        lib.makeBinPath [
          pkgs.coreutils
          pkgs.util-linux
          pkgs.openssh
          pkgs.gawk
          pkgs.git
        ]
      }
  '';
}
