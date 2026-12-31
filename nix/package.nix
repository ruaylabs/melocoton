{ lib
, stdenv
, fetchurl
, dpkg
, autoPatchelfHook
, wrapGAppsHook3
, gtk3
, webkitgtk_4_1
, glib-networking
, openssl
, xdg-utils
, version
, source
,
}:

stdenv.mkDerivation {
  pname = "melocoton";
  inherit version;
  src = fetchurl { inherit (source) url sha256; };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
  ];
  buildInputs = [
    gtk3
    webkitgtk_4_1
    glib-networking
    openssl
    stdenv.cc.cc.lib
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x "$src" .
    runHook postUnpack
  '';

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 usr/bin/melocoton "$out/bin/melocoton"
    install -Dm755 usr/bin/webserver "$out/bin/webserver"
    cp -r usr/share "$out/share"
    runHook postInstall
  '';

  # Tauri resolves the Burrito sidecar next to its own executable.
  postFixup = ''
    wrapGApp "$out/bin/melocoton" --prefix PATH : ${lib.makeBinPath [ xdg-utils ]}
  '';

  meta = {
    description = "Keyboard-driven desktop database client";
    homepage = "https://github.com/ruaylabs/melocoton";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "melocoton";
  };
}
