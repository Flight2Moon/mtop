class MpsTop < Formula
  desc "Real-time Apple Silicon GPU, memory, temperature and fan monitoring"
  homepage "https://github.com/Flight2Moon/mtop"
  url "https://github.com/Flight2Moon/mtop/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "ed719330ba1abfd70a3eb48b7e7ce73a727f8977273f697f620f8aafe04f948b"
  license "GPL-3.0-or-later"

  depends_on :macos
  depends_on "cmake" => :build

  def install
    system "cmake", "-S", ".", "-B", "build",
           "-DSKBUILD_PROJECT_VERSION=#{version}",
           *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/metal-top --version")
    assert_match version.to_s, shell_output("#{bin}/mps-top --version")
    assert_match version.to_s, shell_output("#{bin}/mtop --version")
  end
end
