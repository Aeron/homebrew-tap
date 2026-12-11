class Sklz < Formula
  desc "Command-line tool for managing agent skills"
  homepage "https://github.com/Aeron/sklz"
  url "https://github.com/Aeron/sklz/releases/download/1.0.0/sklz-aarch64-apple-darwin.tar.gz"
  sha256 "89d4164dfbdd553c23913d680c46ed9dcd615e48e3451279b1f5d3a2dbdbbf3a"
  license "Zlib"

  uses_from_macos "git"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_arm do
      url "https://github.com/Aeron/sklz/releases/download/1.0.0/sklz-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "565e88b236754db3307a3de2a3297ac560ecb738f1cd6ff39ca1dfea23b885af"
    end

    on_intel do
      url "https://github.com/Aeron/sklz/releases/download/1.0.0/sklz-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "8fb72fa2ca774e6e086ee487bdc4fe271bb296d287d73b701d598961fcd9164e"
    end

    depends_on "patchelf" => :build
  end

  def install
    bin.install "sklz"

    # Homebrew's loader can use brewed glibc on older Linux hosts
    if OS.linux?
      system "patchelf", "--set-interpreter", HOMEBREW_PREFIX/"lib/ld.so", bin/"sklz"
    end
  end

  test do
    assert_equal "sklz #{version}", shell_output("#{bin}/sklz --version").strip

    skill = testpath/".agents/skills/example/SKILL.md"
    skill.dirname.mkpath
    skill.write("---\nname: example\ndescription: Test skill\n---\n")
    assert_equal "example (unmanaged)", shell_output("#{bin}/sklz list").strip
  end
end
