#!/bin/bash
# CI only: the real MeradOSDesign4 package is a private sibling checkout
# (see project.yml). The iOS unit tests never look at colours or fonts, so a
# stand-in with the same names is enough to compile the app target.
# Never overwrites an existing checkout.
set -euo pipefail
cd "$(dirname "$0")/../.."

pkg="../meradOS/merados-design4"
if [ -e "$pkg" ]; then
    echo "design system already present: $pkg"
    exit 0
fi
mkdir -p "$pkg/Sources/MeradOSDesign4"

cat > "$pkg/Package.swift" <<'SWIFT'
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MeradOSDesign4",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "MeradOSDesign4", targets: ["MeradOSDesign4"])],
    targets: [.target(name: "MeradOSDesign4")]
)
SWIFT

{
    echo 'import SwiftUI'
    echo 'public enum MD4 {'
    echo '    public enum SemColor {'
    grep -rhoE 'MD4\.SemColor\.[A-Za-z0-9]+' MeisterIOS MeisterWidget MeisterMacOS | sort -u |
        sed -E 's/.*\.([A-Za-z0-9]+)$/        public static let \1 = Color.primary/'
    echo '    }'
    echo '    public enum Typo {'
    grep -rhoE 'MD4\.Typo\.[A-Za-z0-9]+' MeisterIOS MeisterWidget MeisterMacOS | sort -u | grep -v '\.tabular$' |
        sed -E 's/.*\.([A-Za-z0-9]+)$/        public static let \1 = Font.body/'
    echo '        public static func tabular(_ font: Font) -> Font { font.monospacedDigit() }'
    echo '    }'
    echo '    public enum Radii {'
    grep -rhoE 'MD4\.Radii\.[A-Za-z0-9]+' MeisterIOS MeisterWidget MeisterMacOS | sort -u |
        sed -E 's/.*\.([A-Za-z0-9]+)$/        public static let \1: CGFloat = 12/'
    echo '    }'
    echo '}'
} > "$pkg/Sources/MeradOSDesign4/MeradOSDesign4.swift"
echo "stub design system written: $pkg"
