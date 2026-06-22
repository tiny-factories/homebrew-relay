# Homebrew formula for the Relay CLI (`@tiny-factories/relay-cli`).
#
# Approach: install straight from the published npm registry tarball.
# `@tiny-factories/relay-cli` is a Node program distributed via npm, so the idiomatic
# Homebrew pattern is to point `url` at the registry .tgz, depend on
# `node`, and let `Language::Node`'s `std_npm_args` do a global-style
# install into the formula prefix. This pins an exact version + sha256
# (reproducible, auditable) rather than running `npm install -g @tiny-factories/relay-cli`
# at build time, which Homebrew audit rejects (no network installs, no
# pinned artifact). `brew install relay` then symlinks the `relay` bin.
class Relay < Formula
  desc "Start, install, and supervise the Relay server + workers"
  homepage "https://relay.tinyfactories.space"
  # npm registry tarball for the pinned version. The path is
  # https://registry.npmjs.org/<pkg>/-/<unscoped-name>-<version>.tgz
  url "https://registry.npmjs.org/@tiny-factories/relay-cli/-/relay-cli-0.1.0.tgz"
  # sha256 of the published tarball above. On each release recompute with:
  #   curl -sL <url above> | shasum -a 256
  sha256 "e80de1a241a24a3997ef883fccb01298466f0b0d825106af532f722b481de78b"
  license "MIT"

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir["#{libexec}/bin/*"]
  end

  test do
    # Runs the CLI with no arguments. The CLI prints its usage banner and
    # exits non-zero (1) by design, so we assert on the banner text rather
    # than the exit status. This requires no running Relay server.
    output = shell_output("#{bin}/relay 2>&1", 1)
    assert_match "Relay — start and supervise", output
    assert_match "relay config", output
  end
end
