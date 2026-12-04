# frozen_string_literal: true

class Lapis < Formula
  desc "Command-line and MCP access to Lapis notes"
  homepage "https://github.com/lapismd/lapis-server"
  version "2.12.2"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.12.2/lapis-v2.12.2-macos-arm64.tar.gz"
      sha256 "957f4c9cf85e3ac266294cdbf4c61c7d0886d11411629f8ded76e8799e3d5cdd"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.12.2/lapis-v2.12.2-linux-arm64.tar.gz"
      sha256 "c2db59b4884cf92e9e25113a5812e82f952a298da5f8f6957c87f09b14a42342"
    end
    on_intel do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.12.2/lapis-v2.12.2-linux-x64.tar.gz"
      sha256 "8b0daf920ba0db2a95f2a401f45bdceb4283b4b91cb13dc40402031fc8704616"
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
