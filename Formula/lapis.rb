# frozen_string_literal: true

class Lapis < Formula
  desc "Command-line and MCP access to Lapis notes"
  homepage "https://github.com/lapismd/lapis-server"
  version "2.17.0"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.17.0/lapis-v2.17.0-macos-arm64.tar.gz"
      sha256 "008530334a12355554205826092aee65052314469acb6878687ff32994f3ad1b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.17.0/lapis-v2.17.0-linux-arm64.tar.gz"
      sha256 "6ae4c88d48e483241428950de43e556ea830664084407a9fc08dac2183cc4174"
    end
    on_intel do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.17.0/lapis-v2.17.0-linux-x64.tar.gz"
      sha256 "0637fd424d05a06fc40362d864da9a1f63287ff16027f0878922f34783f04f65"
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
