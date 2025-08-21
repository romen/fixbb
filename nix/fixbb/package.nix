{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  coreutils,
  gawk,
  ghostscript,
}:
stdenvNoCC.mkDerivation rec {
  pname = "fixbb";
  version = "0.31";

  src = fetchurl {
    # upstream single-file script
    urls = [
      "https://raw.githubusercontent.com/romen/fixbb/refs/heads/mirror/fixbb"
      "http://www.gnuplot.info/scripts/files/fixbb"
    ];
    sha256 = "1vbq71g0vrlfmqqi2snzgibn7znfhkaqcsbh2qf7vgwfwc2cc8ak";
  };

  # it’s a single script; no unpacking, patching, nor building
  dontUnpack = true;
  dontPatch = true;
  dontBuild = true;

  nativeBuildInputs = [makeWrapper];

  installPhase = ''
    install -Dm0755 "$src" "$out/bin/fixbb"

    # Ensure it uses Ghostscript from the store
    substituteInPlace "$out/bin/fixbb" \
      --replace "/usr/bin/gs" "gs" \
      --replace "gsort" "sort"

    # give it a sane PATH for coreutils/awk/gs/head/cut/etc.
    wrapProgram "$out/bin/fixbb" \
      --prefix PATH : ${lib.makeBinPath [coreutils gawk ghostscript]}
  '';

  meta = {
    license = lib.licenses.gpl2;
    homepage = "http://www.gnuplot.info/scripts/";
    description = "Fix the BoundingBox of EPS/PS files using Ghostscript";
    maintainers = with lib.maintainers; [];
  };
}
