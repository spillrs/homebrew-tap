class Spill < Formula
  desc "BitTorrent client and daemon"
  homepage "https://spill.rs"
  version "0.9.0"
  license "Apache-2.0"

  depends_on :macos

  on_arm do
    url "https://github.com/spillrs/spill/releases/download/v0.9.0/spill-0.9.0-aarch64-apple-darwin.tar.gz"
    sha256 "1f07ee4932eda3a829d0482a51421bf2c1416c33104211ac34e3d3cb311087e7"
  end

  on_intel do
    url "https://github.com/spillrs/spill/releases/download/v0.9.0/spill-0.9.0-x86_64-apple-darwin.tar.gz"
    sha256 "d1d2e3be400129cd0b270535cab7af0defd54cdb035aa1ced80c36a1abec4f5e"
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
