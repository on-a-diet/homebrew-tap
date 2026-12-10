class Onadiet < Formula
  desc "Shrink PDFs, images, and folders under a size limit — local and safe"
  homepage "https://onadiet.pages.dev"
  url "https://registry.npmjs.org/onadiet/-/onadiet-0.2.1.tgz"
  sha256 "7147dcf2fcb7299f0e3a19c1ac149fd4f368ed0e846ae6c05c1c800594d185eb"
  license "Apache-2.0"

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir["#{libexec}/bin/*"]
  end

  test do
    assert_match "diet", shell_output("#{bin}/diet --help 2>&1")
  end
end
