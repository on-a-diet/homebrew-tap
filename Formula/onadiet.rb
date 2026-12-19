class Onadiet < Formula
  desc "Shrink PDFs, images, and folders under a size limit — local and safe"
  homepage "https://onadiet.pages.dev"
  url "https://registry.npmjs.org/onadiet/-/onadiet-0.3.0.tgz"
  sha256 "49b4f93904955ba68a3cb9515907d6b675766f78fda35da3d94c3b8259fe4aac"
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
