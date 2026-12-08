class MemliteMcp < Formula
  desc "Local-only MCP server and CLI for persistent, searchable agent memory"
  homepage "https://github.com/Aeron/memlite-mcp"
  url "https://github.com/Aeron/memlite-mcp/releases/download/1.2.0/memlite-aarch64-apple-darwin.tar.gz"
  sha256 "02896897cbcff0cfdf609c82eb59c4fc203b74533695e5181ce994f4d3d59380"
  license "Zlib"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :ventura
  end

  on_linux do
    on_arm do
      url "https://github.com/Aeron/memlite-mcp/releases/download/1.2.0/memlite-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "51d9ab3afb82cb4b749972c49e2a86f55a4cf293ca11f584eda3abc8dcbe6e42"
    end

    on_intel do
      url "https://github.com/Aeron/memlite-mcp/releases/download/1.2.0/memlite-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "f3c98a12008de0e3be4ed3752d6511f83b6cef68d4480582a416a57cb9481310"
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
