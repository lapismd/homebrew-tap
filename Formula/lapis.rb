# frozen_string_literal: true

class Lapis < Formula
  desc "Command-line and MCP access to Lapis notes"
  homepage "https://github.com/lapismd/lapis-server"
  version "2.20.0"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.20.0/lapis-v2.20.0-macos-arm64.tar.gz"
      sha256 "12de98257c96f85264c29961c8ef919ff8b51c94380f3f4a1fedf8104c2db406"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.20.0/lapis-v2.20.0-linux-arm64.tar.gz"
      sha256 "2e784fd3bb5d22cb708c9fa32fe9184e2386806e70bc231f1d921de6086e37df"
    end
    on_intel do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.20.0/lapis-v2.20.0-linux-x64.tar.gz"
      sha256 "d0d93dc7e03f5a51e738795b502bfecd7ec307684984d5c6a16e7e41f8534a43"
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
