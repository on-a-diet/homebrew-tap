class Onadiet < Formula
  desc "Shrink PDFs, images, and folders under a size limit — local and safe"
  homepage "https://onadiet.pages.dev"
  url "https://registry.npmjs.org/onadiet/-/onadiet-0.2.0.tgz"
  sha256 "a91286e529924b722bad27682408dea31d766c70b095636ed524a345bcc59c5a"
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
