class MemliteMcp < Formula
  desc "Local-only MCP server and CLI for persistent, searchable agent memory"
  homepage "https://github.com/Aeron/memlite-mcp"
  url "https://github.com/Aeron/memlite-mcp/releases/download/1.1.1/memlite-aarch64-apple-darwin.tar.gz"
  sha256 "30e965508a428f28c52a58b87c1a9f612251b73ea6130605e77efa4fe237cc3a"
  license "Zlib"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :ventura
  end

  on_linux do
    on_arm do
      url "https://github.com/Aeron/memlite-mcp/releases/download/1.1.1/memlite-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "4e51eb1b128d92f8b2826d3c501435afa872018836e91dc84b62ed01cad5cbee"
    end

    on_intel do
      url "https://github.com/Aeron/memlite-mcp/releases/download/1.1.1/memlite-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "aa699854f24519e5149acef133961770245bfe3b6894a1252f1f9fbeb3126288"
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
