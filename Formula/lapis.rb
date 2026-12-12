# frozen_string_literal: true

class Lapis < Formula
  desc "Command-line and MCP access to Lapis notes"
  homepage "https://github.com/lapismd/lapis-server"
  version "2.18.0"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.18.0/lapis-v2.18.0-macos-arm64.tar.gz"
      sha256 "cf81d80d8daba11236e95a7c08d9d6b22547fe1c299082ed0a8bdcd2165046dd"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.18.0/lapis-v2.18.0-linux-arm64.tar.gz"
      sha256 "6353042cfb1f879a21c94b337cce79591dd9cbf4cde95e6036ad189fa9de79fc"
    end
    on_intel do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.18.0/lapis-v2.18.0-linux-x64.tar.gz"
      sha256 "5346c9d0a39a1a4284e9c5b65e685c3cdf5c2d3c936787c3388979b6bb90bccb"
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
