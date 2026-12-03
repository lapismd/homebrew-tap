# frozen_string_literal: true

class Lapis < Formula
  desc "Command-line and MCP access to Lapis notes"
  homepage "https://github.com/lapismd/lapis-server"
  version "2.12.0"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.12.0/lapis-v2.12.0-macos-arm64.tar.gz"
      sha256 "e0b4ab5b1f84ca01ee310537f47370debe400a9780727427cff1b8376725a672"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.12.0/lapis-v2.12.0-linux-arm64.tar.gz"
      sha256 "7a5a10309f535b61701a736feae313cfb3d014b7641882219da03bfa18d525ba"
    end
    on_intel do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.12.0/lapis-v2.12.0-linux-x64.tar.gz"
      sha256 "a526c51b5856dc061e84d45b9d7f0829ed6c8d5a7199a1c9372010afb1e3003d"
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
