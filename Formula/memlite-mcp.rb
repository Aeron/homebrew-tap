class MemliteMcp < Formula
  desc "Local-only MCP server and CLI for persistent, searchable agent memory"
  homepage "https://github.com/Aeron/memlite-mcp"
  url "https://github.com/Aeron/memlite-mcp/releases/download/1.2.1/memlite-aarch64-apple-darwin.tar.gz"
  sha256 "b7c2881188e90577aeb12c370b9c7a3d34d8139f9e210ab56c94a561ce9fd33d"
  license "Zlib"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :ventura
  end

  on_linux do
    on_arm do
      url "https://github.com/Aeron/memlite-mcp/releases/download/1.2.1/memlite-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "9128c854fa4db56380ae5bcc394f24ed2876c99b4669916060b2d16fb270fb7f"
    end

    on_intel do
      url "https://github.com/Aeron/memlite-mcp/releases/download/1.2.1/memlite-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c3a9306bc8c300ffb246486f6c2d17ce347dfacc9002c5b930ee6136156da208"
    end

    depends_on "patchelf" => :build
    depends_on "openssl@3"
  end

  def install
    if OS.mac? && MacOS.full_version < Version.new("13.4")
      odie "MemLite requires macOS 13.4 or newer."
    end

    bin.install "memlite"

    # Adapting upstream binaries to Homebrew's runtime library paths
    if OS.linux?
      system "patchelf",
             "--set-interpreter", HOMEBREW_PREFIX/"lib/ld.so",
             "--set-rpath", "#{formula_opt_lib("openssl@3")}:#{HOMEBREW_PREFIX}/lib",
             bin/"memlite"
    end
  end

  test do
    assert_match "memlite #{version}", shell_output("#{bin}/memlite --version")
  end
end
