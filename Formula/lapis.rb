# frozen_string_literal: true

class Lapis < Formula
  desc "Command-line and MCP access to Lapis notes"
  homepage "https://github.com/lapismd/lapis-server"
  version "2.13.0"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.13.0/lapis-v2.13.0-macos-arm64.tar.gz"
      sha256 "009edb0ffde5cea642fa720112c3c5aac3e5d852c18cc90bf14f44635b031072"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.13.0/lapis-v2.13.0-linux-arm64.tar.gz"
      sha256 "23e14f50875d0c39675baf997273e54e848a42f93d82d447ed61b35a20d8ade8"
    end
    on_intel do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.13.0/lapis-v2.13.0-linux-x64.tar.gz"
      sha256 "101289fa76251d0e7db40716a982847d5ffda9e7e7bb6bf8153794ede8a6eec6"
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
