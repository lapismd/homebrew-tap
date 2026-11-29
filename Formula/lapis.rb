# frozen_string_literal: true

class Lapis < Formula
  desc "Command-line and MCP access to Lapis notes"
  homepage "https://github.com/lapismd/lapis-server"
  version "2.11.0"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.11.0/lapis-v2.11.0-macos-arm64.tar.gz"
      sha256 "b3bc80db404bdf0d2dc3fc718b608a52d640f040e7e0ef5b14508887cc3e4783"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.11.0/lapis-v2.11.0-linux-arm64.tar.gz"
      sha256 "2a9ff741a565be0cce19bd2a1a6a008cd10bdb7e9940f5b8c96e0e92a1516aaf"
    end
    on_intel do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.11.0/lapis-v2.11.0-linux-x64.tar.gz"
      sha256 "aa5fbd7ba1f90a56c5f7412e4220385370fa84d03af14d7813d702ef7b9775df"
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
