class Onadiet < Formula
  desc "Shrink PDFs, images, and folders under a size limit — local and safe"
  homepage "https://onadiet.pages.dev"
  url "https://registry.npmjs.org/onadiet/-/onadiet-0.1.1.tgz"
  sha256 "095a5fa7eeb847451d5653dd5de8219c938fa86a95af9f56c2bc659ac3845575"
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
