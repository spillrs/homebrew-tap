class Spill < Formula
  desc "BitTorrent client and daemon"
  homepage "https://spill.rs"
  version "0.8.5"
  license "Apache-2.0"

  depends_on :macos

  on_arm do
    url "https://github.com/spillrs/spill/releases/download/v0.8.5/spill-0.8.5-aarch64-apple-darwin.tar.gz"
    sha256 "9b6ecbe15751e0d616b24077a9dc2be6c5b6ad29d64c65437eec636e4ac5a461"
  end

  on_intel do
    url "https://github.com/spillrs/spill/releases/download/v0.8.5/spill-0.8.5-x86_64-apple-darwin.tar.gz"
    sha256 "248fcf518d84b4ecdffbe0fd1e544603fc93b8aad78ff8266fc60ffa6c9621ef"
  end

  def install
    bin.install "spill"
  end

  service do
    run [opt_bin/"spill", "serve"]
    keep_alive successful_exit: false
    error_log_path var/"log/spill.log"
  end

  test do
    assert_equal "spill #{version}", shell_output("#{bin}/spill --version").strip
  end
end
