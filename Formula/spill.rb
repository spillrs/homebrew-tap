class Spill < Formula
  desc "BitTorrent client and daemon"
  homepage "https://spill.rs"
  version "0.8.6"
  license "Apache-2.0"

  depends_on :macos

  on_arm do
    url "https://github.com/spillrs/spill/releases/download/v0.8.6/spill-0.8.6-aarch64-apple-darwin.tar.gz"
    sha256 "e90bcaccaa638a4621a0c59868d88e522eb2ae35bbbf7c127610bead0e2b6833"
  end

  on_intel do
    url "https://github.com/spillrs/spill/releases/download/v0.8.6/spill-0.8.6-x86_64-apple-darwin.tar.gz"
    sha256 "40d7a09e336c8d1943699492043b5ba8f2e64a6e8f6e8822160594ebf9cbbfc5"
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
