class Spill < Formula
  desc "BitTorrent client and daemon"
  homepage "https://spill.rs"
  version "0.8.4"
  license "Apache-2.0"

  depends_on :macos

  on_arm do
    url "https://github.com/spillrs/spill/releases/download/v0.8.4/spill-0.8.4-aarch64-apple-darwin.tar.gz"
    sha256 "d949cae2afefdb4a148381cbf95c38a74a820851aac57065928fa969c1002290"
  end

  on_intel do
    url "https://github.com/spillrs/spill/releases/download/v0.8.4/spill-0.8.4-x86_64-apple-darwin.tar.gz"
    sha256 "7f68e71b54b9a68dd97acc8f6d50b099f96537a2baad7155fabe089cd5951806"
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
