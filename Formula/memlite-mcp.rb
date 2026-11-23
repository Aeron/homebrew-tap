class MemliteMcp < Formula
  desc "Local-only MCP server and CLI for persistent, searchable agent memory"
  homepage "https://github.com/Aeron/memlite-mcp"
  url "https://github.com/Aeron/memlite-mcp/releases/download/1.0.0/memlite-aarch64-apple-darwin.tar.gz"
  sha256 "3a6c60a8e09844f29f9b2efd7eaf774cf8f924694a2255be3716107bde5e480c"
  license "Zlib"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :ventura
  end

  on_linux do
    on_arm do
      url "https://github.com/Aeron/memlite-mcp/releases/download/1.0.0/memlite-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "7b82fbbf89c4e7d037c2a45e7371f1a8411d26b60ea4ce97832eedc5d22ae01c"
    end

    on_intel do
      url "https://github.com/Aeron/memlite-mcp/releases/download/1.0.0/memlite-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "6f878397c1d6a14219fc04ffd00f0bf8fbfc8758311c390c0a4d9aa30d4612b6"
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

    # Exercising database access without downloading an embedding model
    (testpath/"project").mkpath
    output = shell_output("#{bin}/memlite tool stats --format json --project-path project --db-dir db")
    stats = JSON.parse(output)
    assert_equal 0, stats.fetch("total_memories")
    assert_equal 0, stats.fetch("total_relations")
  end
end
