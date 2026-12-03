# frozen_string_literal: true

class Lapis < Formula
  desc "Command-line and MCP access to Lapis notes"
  homepage "https://github.com/lapismd/lapis-server"
  version "2.12.1"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.12.1/lapis-v2.12.1-macos-arm64.tar.gz"
      sha256 "fc154a1625c01fe90d23931ab1eac2511164e9c0fc96bd2466ffd13a1d92c5cd"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.12.1/lapis-v2.12.1-linux-arm64.tar.gz"
      sha256 "91d31d7cd1b3125cbd8481153492dc538386f8b2539a072971b197ed2c08dd53"
    end
    on_intel do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.12.1/lapis-v2.12.1-linux-x64.tar.gz"
      sha256 "ad612910d85d398d8ab3d63b3c8f7f888ac7e74852fc17e57bf0b948dcfdc0c4"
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
