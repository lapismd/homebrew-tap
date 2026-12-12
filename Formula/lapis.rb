# frozen_string_literal: true

class Lapis < Formula
  desc "Command-line and MCP access to Lapis notes"
  homepage "https://github.com/lapismd/lapis-server"
  version "2.16.0"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.16.0/lapis-v2.16.0-macos-arm64.tar.gz"
      sha256 "7fa0af71e2b564103fb1b88cf2b5f81f0fca9961c7d18e79996ddd30d709ebb9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.16.0/lapis-v2.16.0-linux-arm64.tar.gz"
      sha256 "8d548dfbf47f24d03f18fb4f79ea0d2b7c961d4630df50819b763e9a047f5ae0"
    end
    on_intel do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.16.0/lapis-v2.16.0-linux-x64.tar.gz"
      sha256 "8d27e93c58977687047a233a384b6b62185c4f1ac20915e0e9e4e1dfc8f812a6"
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
