# frozen_string_literal: true

class Lapis < Formula
  desc "Command-line and MCP access to Lapis notes"
  homepage "https://github.com/lapismd/lapis-server"
  version "2.14.0"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.14.0/lapis-v2.14.0-macos-arm64.tar.gz"
      sha256 "d992b82fa942652cf5a65b55767a056c9bb22844ab77a2eeff55627e48460d50"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.14.0/lapis-v2.14.0-linux-arm64.tar.gz"
      sha256 "4ea8b71abe5ee675b2b85472ca8a19d8829c7f77607a2992998a1ab9a0c7825d"
    end
    on_intel do
      url "https://github.com/lapismd/lapis-server/releases/download/v2.14.0/lapis-v2.14.0-linux-x64.tar.gz"
      sha256 "5a41f1ad6706202ad2a39034b1811c9f90a28794060c9ce66a43bc605b8d329a"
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
