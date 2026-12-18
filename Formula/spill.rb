class Spill < Formula
  desc "BitTorrent client and daemon"
  homepage "https://spill.rs"
  version "0.9.2"
  license "Apache-2.0"

  depends_on :macos

  on_arm do
    url "https://github.com/spillrs/spill/releases/download/v0.9.2/spill-0.9.2-aarch64-apple-darwin.tar.gz"
    sha256 "4d6455a8f89a4606f482b88582128cbe850902895a600cbb49fd0339c935fd8e"
  end

  on_intel do
    url "https://github.com/spillrs/spill/releases/download/v0.9.2/spill-0.9.2-x86_64-apple-darwin.tar.gz"
    sha256 "d147ab8c0103968e0a05dbc6321da781f3dd74e0574f46e81a3d71a2a1001188"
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
