#!/bin/sh
# Builds RegelRecht's engine (`evaluate`, `validate`) from the pinned sources,
# without root: rustup into ~/.cargo, and zig (pip package `ziglang`) as the C
# compiler and linker when the machine has no `cc`. Takes 10-20 minutes on
# two cores the first time.
set -e
cd "$(dirname "$0")"
sh fetch_sources.sh
if ! command -v cargo >/dev/null 2>&1 && [ ! -x "$HOME/.cargo/bin/cargo" ]; then
    curl -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --no-modify-path
fi
PATH="$HOME/.cargo/bin:$PATH"
if ! command -v cc >/dev/null 2>&1; then
    python3 -m pip install -q ziglang
    mkdir -p .cache/zigbin
    # zig does not parse Rust's target names (`--target=x86_64-unknown-linux-gnu`,
    # which the `cc` crate passes): the wrappers drop the vendor part.
    for t in cc gcc c++; do
        z=cc; [ "$t" = c++ ] && z=c++
        cat > .cache/zigbin/$t <<EOW
#!/bin/sh
for a in "\$@"; do
    shift
    case "\$a" in --target=*-unknown-*) a="--target=\$(echo "\${a#--target=}" | sed 's/-unknown-/-/')" ;; esac
    set -- "\$@" "\$a"
done
exec python3 -m ziglang $z "\$@"
EOW
    done
    printf '#!/bin/sh\nexec python3 -m ziglang ar "$@"\n' > .cache/zigbin/ar
    chmod +x .cache/zigbin/*
    PATH="$PWD/.cache/zigbin:$PATH"
fi
cd .cache/regelrecht/packages
# RUSTFLAGS set: the workspace's config links with mold, which we do not have.
export RUSTFLAGS="${RUSTFLAGS:--C debuginfo=0}"
CARGO_BUILD_JOBS=2 cargo build --release -p regelrecht-engine --bin evaluate
echo "engine at .cache/regelrecht/packages/target/release/evaluate"
# `sh fetch_oracle.sh bdd` also builds RegelRecht's own BDD runner (the
# `bdd` test target), which takes the scenarios' data tables (rr_bdd.pl).
if [ "$1" = bdd ]; then
    CARGO_BUILD_JOBS=2 cargo test --release -p regelrecht-engine --test bdd --no-run
    echo "BDD runner built (rr_bdd.pl finds it under target/release/deps)"
fi
