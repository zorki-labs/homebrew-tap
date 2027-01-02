require "English"

class Zorki < Formula
  desc "Inspect Agent Skills, scripts, and MCP configurations"
  homepage "https://github.com/zorki-labs/zorki"
  url "https://github.com/zorki-labs/zorki/releases/download/v0.1.1/zorki-0.1.1-source.tar.gz"
  sha256 "0e79658434e394c62875aad3615fddde02ac8f4c02755138b5a870e601543ba3"
  license "Apache-2.0"

  on_macos do
    depends_on "rust" => :build
  end

  on_linux do
    on_arm do
      url "https://github.com/zorki-labs/zorki/releases/download/v0.1.1/zorki-0.1.1-linux-arm64.tar.gz"
      sha256 "390c1f9e654a9e2d041c41e745e8c36638102982224dde23e48f084a7b35d819"
    end
    on_intel do
      url "https://github.com/zorki-labs/zorki/releases/download/v0.1.1/zorki-0.1.1-linux-amd64.tar.gz"
      sha256 "c0f04512646568730f2310d4c6366a4060f0371caefc526cd3276b8d4311fa8c"
    end
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args if OS.mac?
  end

  def install
    if OS.mac?
      ENV["RUSTC"] = (formula_opt_bin("rust")/"rustc").to_s
      system "cargo", "install", *std_cargo_args(path: "crates/zorki")
      system "/usr/bin/python3", "tools/distribution/archive.py", "homebrew-notices", "zorki-notices"
      doc.install "tools/distribution/pilot-readme.md" => "README.md"
      doc.install "LICENSE", "zorki-notices/THIRD-PARTY-LICENSES",
                  "zorki-notices/RUST-STANDARD-LIBRARY-COPYRIGHT.html"

      fixtures = buildpath/"crates/zorki/tests/fixtures/packages"
      example = pkgshare/"example/report-format"
      example.install fixtures/"report-format.md" => "SKILL.md"
      (example/"scripts").install fixtures/"network.txt" => "format.py"
    else
      require_system_glibc
      bin.install "zorki"
      doc.install "README.md", "LICENSE", "THIRD-PARTY-LICENSES", "RUST-STANDARD-LIBRARY-COPYRIGHT.html"
      pkgshare.install "example"
    end
  end

  test do
    cli = bin/"zorki"
    assert_equal "zorki #{version}", Utils.safe_popen_read(cli, "--version").strip
    demo = Utils.safe_popen_read(cli, "demo")
    assert_match "ZORKI | Built-in Skill demo", demo
    assert_match "CAP-001", demo
    assert_match "scripts/format.py:2", demo
    assert_match "Coverage: Complete", demo
    example = (pkgshare/"example/report-format").realpath
    report = Utils.safe_popen_read(cli, "inspect", example, "--allow-redirected-output")
    assert_match "CAP-001", report
    assert_match "scripts/format.py:2", report
    assert_match "Coverage: Complete", report
  end

  private

  def require_system_glibc
    loader = if Hardware::CPU.arm?
      "/lib/ld-linux-aarch64.so.1"
    else
      "/lib64/ld-linux-x86-64.so.2"
    end
    getconf = ["/usr/bin/getconf", "/bin/getconf"].find { |path| File.executable?(path) }
    if File.executable?(loader) && getconf
      # Query the system loader with an empty environment to bypass Homebrew's library paths.
      output = IO.popen([loader, getconf, "GNU_LIBC_VERSION"], err: File::NULL, unsetenv_others: true, &:read)
    end
    if output && $CHILD_STATUS.success?
      version = output.match(/\Aglibc (\d+\.\d+(?:\.\d+)?)\s*\z/)&.[](1)
    end
    return if version && Version.new(version) >= Version.new("2.34")

    version ||= "unknown"
    odie "Zorki requires system glibc 2.34 or later on Linux (detected #{version})."
  end
end
