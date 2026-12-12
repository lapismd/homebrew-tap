# frozen_string_literal: true

class Lapis < Formula
  desc "Command-line and MCP access to Lapis notes"
  homepage "https://github.com/lapismd/lapis-server"
  version "2.19.0"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.19.0/lapis-v2.19.0-macos-arm64.tar.gz"
      sha256 "b42addc136d17e98d594d9bf3c3de1bf367156f97facc778e7e9e64b57500173"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.19.0/lapis-v2.19.0-linux-arm64.tar.gz"
      sha256 "08bac2a6200cab632cdb11fc6484ca64f96849879953bcd6e93fd082cd9ad6f7"
    end
    on_intel do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.19.0/lapis-v2.19.0-linux-x64.tar.gz"
      sha256 "7357bec12d31259ce22bb69a107a706e09c7fdd2af07c8e5b47a1c27ebb6bc50"
    end
  end

  def install
    bin.install "lapis"
    prefix.install "README.md"
  end

  test do
    assert_match "lapis #{version}", shell_output("#{bin}/lapis --version")
    assert_match "MCP", shell_output("#{bin}/lapis --help")
  end
end
