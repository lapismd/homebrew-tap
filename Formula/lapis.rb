# frozen_string_literal: true

class Lapis < Formula
  desc "Command-line and MCP access to Lapis notes"
  homepage "https://github.com/lapismd/lapis-server"
  version "2.15.0"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.15.0/lapis-v2.15.0-macos-arm64.tar.gz"
      sha256 "da1f8d0063f1e9a238676c6c9adcaccdddc0236669de358f37ef1b8016e0d658"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.15.0/lapis-v2.15.0-linux-arm64.tar.gz"
      sha256 "e55555ef4d3d9edf725294021b3bf413071216a24d34d556f4b38942886572b8"
    end
    on_intel do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.15.0/lapis-v2.15.0-linux-x64.tar.gz"
      sha256 "244638fb41fe9c7b11f7432ae6c76cb3ecb50e3363a67b7371e3404e23bceaa3"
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
