{ lib
, stdenv
, fetchurl
, p7zip
, cpio
,
}:
stdenv.mkDerivation rec {
  pname = "apple-fonts";
  version = "1";

  pro = fetchurl {
    url = "https://devimages-cdn.apple.com/design/resources/download/SF-Pro.dmg";
    sha256 = "sha256-W5FliCV8KIw7PISpE96NUmipbppqCYofjZFgQodGBcY=";
  };

  compact = fetchurl {
    url = "https://devimages-cdn.apple.com/design/resources/download/SF-Compact.dmg";
    sha256 = "sha256-R2AE8EJpRIDKRlar5JNrJ1mOPVhCYViiCWGSeiIRutI=";
  };

  mono = fetchurl {
    url = "https://devimages-cdn.apple.com/design/resources/download/SF-Mono.dmg";
    sha256 = "sha256-bUoLeOOqzQb5E/ZCzq0cfbSvNO1IhW1xcaLgtV2aeUU=";
  };

  ny = fetchurl {
    url = "https://devimages-cdn.apple.com/design/resources/download/NY.dmg";
    sha256 = "sha256-HC7ttFJswPMm+Lfql49aQzdWR2osjFYHJTdgjtuI+PQ=";
  };

  nativeBuildInputs = [ p7zip cpio ];

  sourceRoot = ".";

  dontUnpack = true;

  installPhase = ''
    mkdir -p $out/fontfiles
    for dmg in ${pro} ${mono} ${compact} ${ny}; do
      work=$(mktemp -d)
      ( cd $work
        7z x $dmg >/dev/null
        find . -name '*.pkg' -exec 7z x {} >/dev/null \;
        payload=$(find . -name 'Payload~' | head -n1)
        cpio -idm --quiet < "$payload" || 7z x "$payload" >/dev/null
        cp Library/Fonts/* $out/fontfiles/ 2>/dev/null || find . -path '*Library/Fonts/*' -type f -exec cp {} $out/fontfiles/ \;
      )
      rm -rf $work
    done

    mkdir -p $out/usr/share/fonts/OTF $out/usr/share/fonts/TTF
    mv $out/fontfiles/*.otf $out/usr/share/fonts/OTF 2>/dev/null || true
    mv $out/fontfiles/*.ttf $out/usr/share/fonts/TTF 2>/dev/null || true
    rm -rf $out/fontfiles
  '';

  meta = {
    description = "Apple San Francisco, New York fonts";
    homepage = "https://developer.apple.com/fonts/";
    license = lib.licenses.unfree;
  };
}
