{
  lib,
  stdenvNoCC,
  makeWrapper,
  bash,
  coreutils,
  gnugrep,
  gnused,
  gnutar,
  openssl,
  protobuf,
  python3,
  fakeroot,
  squashfsTools,
  cryptsetup,
  wget,
  efitools,
  gnutls,
  version ? "unstable",
}:

let
  tools = [
    "cml_build_guestos"
    "cml_gen_dev_certs"
    "cml_sign_config"
  ];
in
stdenvNoCC.mkDerivation {
  pname = "cml-tools";
  inherit version;

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../cml_tools
      ../device_provisioning
      ../config_overlay
    ];
  };

  nativeBuildInputs = [ makeWrapper ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    make -C cml_tools install prefix=$out
    runHook postInstall
  '';

  postInstall = ''
    for tool in ${lib.escapeShellArgs tools}; do
      wrapProgram $out/bin/$tool \
        --prefix PATH : $out/bin:${
          lib.makeBinPath [
            bash
            coreutils
            gnugrep
            gnused
            gnutar
            openssl
            protobuf
            (python3.withPackages (ps: [ ps.protobuf ]))
            fakeroot
            squashfsTools
            cryptsetup
            wget
            efitools
            gnutls
          ]
        }
    done
  '';

  passthru = { inherit tools; };

  meta = {
    description = "Tools to build and sign GyroidOS GuestOSes and Containers";
    homepage = "https://gyroidos.github.io";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
    mainProgram = "cml_build_guestos";
  };
}
