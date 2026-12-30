#!/bin/sh
# Fetches the three typefaces of the books into books/typeset/fonts, which is not kept in the repository.
# Two are the site's own typefaces, as TTF files, because Typst cannot read the site's WOFF2 copies.
# The third, Source Code Pro, is for code and fingerprints, which the site shows in the device's own monospace face.
# Each file is named by the full commit of its maker's repository and checked against a SHA-256 sum,
# so nobody can change what is fetched. All three are under the SIL Open Font License 1.1 (shared/fonts/ has its text).
# Source Code Pro is copyright 2023 Adobe, with Reserved Font Name 'Source', as Source Sans 3 is.
set -eu
cd "$(dirname "$0")/../typeset"
mkdir -p fonts
SANS=https://raw.githubusercontent.com/adobe-fonts/source-sans/6ff242b93a9b863cbe55a27630e0d2d26bcc11de/TTF
BRIC=https://raw.githubusercontent.com/ateliertriay/bricolage/84745e5b96261ae5f8c6c856e262fe78d1d6efdd/fonts/ttf
CODE=https://raw.githubusercontent.com/adobe-fonts/source-code-pro/d3f1a5962cde503f9409c21e58527611d4a19ef1/TTF
get() { # address, file, sum
  if [ -f "fonts/$2" ] && echo "$3  fonts/$2" | sha256sum -c - >/dev/null 2>&1; then return 0; fi
  curl -fsSL --retry 3 -o "fonts/$2.part" "$1/$2"
  echo "$3  fonts/$2.part" | sha256sum -c - >/dev/null || { echo "The sum of $2 is wrong. Nothing was kept." >&2; rm -f "fonts/$2.part"; exit 1; }
  mv "fonts/$2.part" "fonts/$2"
}
get "$SANS" SourceSans3-Regular.ttf 4644c81b86ec9caaa76b634889968ed3c4f4f52f054855933acc7c2b21e53b0f
get "$SANS" SourceSans3-It.ttf 192afd78f0f54a3c69eaf02d43f4d9a821e9d6110e41d3d25d61a7385cd580e4
get "$SANS" SourceSans3-Semibold.ttf a3f4f8dcf343a8f24dc61951de93f3ba1558b15cd250ba24af8a40e957081b7d
get "$SANS" SourceSans3-SemiboldIt.ttf 8221d5e4bd3cf249e8023a5f8fad024d37c2def0f3d3aa7fd1f5830afda51f34
get "$SANS" SourceSans3-Bold.ttf 9214b9d95e4231c609802815c2646c98174e2102d0d37f88978a7f8e71006e6a
get "$SANS" SourceSans3-BoldIt.ttf 7978291fc1bf314db887e0366853b33c5cf2e964c7b95cfb9ce403a6ec46a842
get "$BRIC" BricolageGrotesque-Medium.ttf 1dd2a3b41e0ce8eff2d9000ce8e79e8a5d9d2f0b22f4e27dc8c59e94894fe50a
get "$BRIC" BricolageGrotesque-SemiBold.ttf 25534ff95de6305903a3f74b237f07d9e32adefec13d0f0a0d99a4b820c6a8cf
get "$BRIC" BricolageGrotesque-Bold.ttf f83cb3f1ddb91bdb02868eeddb4f817b326aef993f96fe6f8a3b40b0f31c689b
get "$BRIC" BricolageGrotesque-ExtraBold.ttf 20ca28c496aef07993031176c1a02da6959682abbc4cbf73776f83e63ef80c00
get "$CODE" SourceCodePro-Regular.ttf 74bd80d3e42a08517cd7e1108ba3d86f2da29ac0f3065be95e0357956ab9db37
get "$CODE" SourceCodePro-Semibold.ttf 014a0fdf42504ee1faf719a96eab5f9ffdade793f1d5c5729ad4606f2aedc765
echo "The fonts are in books/typeset/fonts."
