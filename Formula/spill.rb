class Spill < Formula
  desc "BitTorrent client and daemon"
  homepage "https://spill.rs"
  version "0.9.4"
  license "Apache-2.0"

  depends_on :macos

  on_arm do
    url "https://github.com/spillrs/spill/releases/download/v0.9.4/spill-0.9.4-aarch64-apple-darwin.tar.gz"
    sha256 "21c73df0258f9441429e43595989ec62a7eecfcf1f049eab0344562412ce8df1"
  end

  on_intel do
    url "https://github.com/spillrs/spill/releases/download/v0.9.4/spill-0.9.4-x86_64-apple-darwin.tar.gz"
    sha256 "f6866b9e8c771838d6650682ff2a9a5b3cdcbf62bba20739cadd40da2079f050"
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
