require "digest"

class MemliteMcp < Formula
  desc "Local-only MCP server and CLI for persistent, searchable agent memory"
  homepage "https://github.com/Aeron/memlite-mcp"
  url "https://github.com/Aeron/memlite-mcp/releases/download/1.1.0/memlite-aarch64-apple-darwin.tar.gz"
  sha256 "16cde213d6aec811840bcc5f1112062a1a8987fbbd0c4f6be250f64f9e8181ed"
  license "Zlib"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :ventura
  end

  on_linux do
    on_arm do
      url "https://github.com/Aeron/memlite-mcp/releases/download/1.1.0/memlite-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "6a6f3b2326e7eb8ceb076c31e35aa0f75c39ce02fec721ed93b514f6eef0b708"
    end

    on_intel do
      url "https://github.com/Aeron/memlite-mcp/releases/download/1.1.0/memlite-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c6bc6ddb4e5e6bf7a7741b3b4fdff521a06cb5c81297edd08477f41e35157549"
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

    ENV["HF_ENDPOINT"] = "invalid://memlite-test"

    # Letting MemLite initialize its schema in an isolated database
    project = testpath/"project"
    project.mkpath
    db_dir = testpath/"db"
    db_dir.mkpath
    hash = Digest::SHA256.hexdigest(project.to_s)[0, 16]
    db = db_dir/"project-#{hash}.db"
    db.write("")
    list = [bin/"memlite", "tool", "list", "--format", "json", "--project-path", project, "--db-dir", db_dir,
            "--embedding-model", "bge-small-en-v1.5"]
    assert_empty JSON.parse(shell_output(list.shelljoin))

    # Removing the scratch vector index so system SQLite can seed a row
    system "sqlite3", "-bail", db, <<~SQL
      drop index memories_embedding_idx;
      insert into memories (content, summary, created_at, updated_at)
      values ('Homebrew fixture', 'Formula test', 1, 1);
    SQL
    memories = JSON.parse(shell_output(list.shelljoin))
    assert_equal ["Homebrew fixture"], memories.map { |memory| memory.fetch("content") }
  end
end
