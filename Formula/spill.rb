class Spill < Formula
  desc "BitTorrent client and daemon"
  homepage "https://spill.rs"
  version "0.9.3"
  license "Apache-2.0"

  depends_on :macos

  on_arm do
    url "https://github.com/spillrs/spill/releases/download/v0.9.3/spill-0.9.3-aarch64-apple-darwin.tar.gz"
    sha256 "3c115f5ed5a1c63bc2d226128118ba326fdb93614088bcb18e567e300de06855"
  end

  on_intel do
    url "https://github.com/spillrs/spill/releases/download/v0.9.3/spill-0.9.3-x86_64-apple-darwin.tar.gz"
    sha256 "1c5c19f2e0ab3e08ba9d763042a4912b7d7940996447259a6f7ba2ea650c54c6"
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
