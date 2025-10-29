{
  stdenv,
  qtbase,
  qtwayland,
  qtscxml,
  libtraceevent,
  libtracefs,
  trace-cmd,
  libXi,
  libXmu,
  xhost,
  json_c,
  hwloc,
  freeglut,
  libGLU,
  flex,
  bison,
  libgcc,
  freefont_ttf,
  polkit,
  cmake,
  pkg-config,
  wrapQtAppsHook,
  makeWrapper,
  boost,
}:
stdenv.mkDerivation {
  pname = "modified-kernelshark";
  version = "2.6.1-numatv";
  src = ./.;

  # Available at RUN time of the project
  buildInputs = [
    qtbase
    qtscxml
    qtwayland
    libtraceevent
    libtracefs
    trace-cmd
    trace-cmd.dev
    libXi
    libXmu
    json_c
    hwloc
    freeglut
    libGLU
    flex
    bison
    libgcc
    freefont_ttf
    polkit
    xhost
    boost
  ];

  # Available at BUILD time for the project
  nativeBuildInputs = [
    cmake
    wrapQtAppsHook
    pkg-config
    makeWrapper
  ];

  cmakeFlags = [
    "-D_INSTALL_PREFIX=${placeholder "out"}"
    "-D_POLKIT_INSTALL_PREFIX=${placeholder "out"}"
    "-DPKG_CONGIG_DIR=${placeholder "out"}/lib/pkgconfig"
    "-DTT_FONT_FILE=${freefont_ttf}/share/fonts/truetype/FreeSans.ttf"
  ];

  postInstall = ''
    wrapProgram $out/bin/kshark-su-record \
    --prefix PATH : $out/bin
  '';

  postFixup = ''
    wrapProgram $out/bin/kshark-record \
      --set QT_PLUGIN_PATH $out/lib/qt-6/plugins \
      --set QML2_IMPORT_PATH $out/lib/qt-6/qml
  '';
}
