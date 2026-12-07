#!/bin/bash
set -euo pipefail

# Package version to stamp into manifests before zipping.
# Use env VERSION, or 1st arg, or default to version in translationlist.
VERSION="${VERSION:-${1:-}}"
if [ -z "$VERSION" ]; then
  VERSION=$(python3 -c "import re; t=open('translationlist_flexicontent.xml',encoding='utf-8').read(); m=re.search(r'version=\\\"(4\\.(\\d+))\\\"',t); print('4.'+m.group(2) if m else '')")
fi
if [ -z "$VERSION" ]; then
  echo "ERROR: could not determine VERSION" >&2
  exit 1
fi
echo "Building packages with version $VERSION"

declare -a languageMap=(
  "cs-CZ"
  "de-DE"
  "el-GR"
  "en-GB"
  "es-ES"
  "fr-FR"
  "it-IT"
  "ja-JP"
  "pl-PL"
  "pt-BR"
  "pt-PT"
  "ru-RU"
  "sv-SE"
  "th-TH"
  "tr-TR"
  "zh-TW"
)

# create distribution directory
mkdir -p ./distribution

# create asset for each language
for lang in "${languageMap[@]}"; do
  dir="./translations/$lang"
  if [ ! -d "$dir" ]; then
    echo "WARNING: missing $dir, skipping" >&2
    continue
  fi
  pkg="$dir/pkg_$lang.xml"
  if [ -f "$pkg" ]; then
    # Stamp the package manifest version (do NOT touch the <extension version="..."> attribute)
    python3 -c "import re,sys; p=sys.argv[1]; v=sys.argv[2]; s=open(p,encoding='utf-8').read(); s2,n=re.subn(r'(<version>)\\s*[^<]+\\s*(</version>)', r'\\g<1>'+v+r'\\g<2>', s, count=1); (open(p,'w',encoding='utf-8').write(s2) if n else sys.exit('no <version> tag in '+p))" "$pkg" "$VERSION"
  else
    echo "WARNING: missing $pkg (version not stamped)" >&2
  fi
  pushd "$dir" > /dev/null || exit
  zip -r "$OLDPWD"/distribution/"$lang".zip .
  popd > /dev/null || exit
done
