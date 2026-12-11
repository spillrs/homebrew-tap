class Spill < Formula
  desc "BitTorrent client and daemon"
  homepage "https://spill.rs"
  version "0.8.2"
  license "Apache-2.0"

  depends_on :macos

  on_arm do
    url "https://github.com/spillrs/spill/releases/download/v0.8.2/spill-0.8.2-aarch64-apple-darwin.tar.gz"
    sha256 "c68171502c56d12cca46a5c1c38d4e0b2e0a6e83ad2713a6889def62e6e79dcd"
  end

  on_intel do
    url "https://github.com/spillrs/spill/releases/download/v0.8.2/spill-0.8.2-x86_64-apple-darwin.tar.gz"
    sha256 "5e0d1332650dffbff1ef2d6f2728f721e6aba2a653a14f13f51e81b872797348"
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
