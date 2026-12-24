kubeconform_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$kubeconform_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <kubeconform_version> <build_version> [architecture]"
    echo "Example: $0 0.8.0 1 arm64"
    echo "Example: $0 0.8.0 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, armhf, armel, all"
    exit 1
fi

# Function to map Debian architecture to the kubeconform release asset name.
# Upstream builds static Go binaries (CGO off) for linux amd64, arm64 and
# armv6; the armv6 build (GOARM=6) serves both armhf and armel, like
# lazygit and lazydocker. No i386, ppc64el, s390x or riscv64 builds exist.
get_kubeconform_release() {
    local arch=$1
    case "$arch" in
        "amd64")
            echo "kubeconform-linux-amd64"
            ;;
        "arm64")
            echo "kubeconform-linux-arm64"
            ;;
        "armhf"|"armel")
            echo "kubeconform-linux-armv6"
            ;;
        *)
            echo ""
            ;;
    esac
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local kc_release

    kc_release=$(get_kubeconform_release "$build_arch")
    if [ -z "$kc_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64, armhf, armel"
        return 1
    fi

    echo "Building for architecture: $build_arch using $kc_release"

    # Clean up any previous builds for this architecture
    rm -rf "$kc_release" || true
    rm -f "${kc_release}.tar.gz" || true

    # Download and extract the kubeconform binary for this architecture
    if ! wget -q "https://github.com/yannh/kubeconform/releases/download/v${kubeconform_VERSION}/${kc_release}.tar.gz"; then
        echo "❌ Failed to download kubeconform binary for $build_arch"
        return 1
    fi

    # Tarballs are flat (kubeconform, LICENSE): extract into a per-release directory
    mkdir -p "$kc_release"
    if ! tar -xf "${kc_release}.tar.gz" -C "$kc_release"; then
        echo "❌ Failed to extract kubeconform binary for $build_arch"
        return 1
    fi

    rm -f "${kc_release}.tar.gz"

    if [ ! -f "$kc_release/kubeconform" ]; then
        echo "❌ Unexpected tarball layout: $kc_release/kubeconform not found"
        return 1
    fi

    # One package for every suite: upstream ships one binary per architecture.
    # The fixed ~griffo keeps it below a distro's own build of the same version.
    FULL_VERSION="$kubeconform_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "kubeconform-$build_arch" \
        --build-arg kubeconform_VERSION="$kubeconform_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg KC_RELEASE="$kc_release"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "kubeconform-$build_arch")"
    if ! docker cp "$id:/kubeconform_$FULL_VERSION.deb" - > "./kubeconform_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null 2>&1 || true

    if ! tar -xf "./kubeconform_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up extracted directory
    rm -rf "$kc_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building kubeconform $kubeconform_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    ARCHITECTURES=("amd64" "arm64" "armhf" "armel")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la kubeconform_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi
