# on-a-diet/homebrew-tap

[Homebrew](https://brew.sh) tap for **[onadiet](https://github.com/on-a-diet/onadiet)** — put your files on a diet: shrink PDFs, images, and folders under a size limit, locally and safely, with an honest before/after receipt.

## Install

```sh
brew tap on-a-diet/tap
brew install onadiet
```

Then:

```sh
diet report.pdf --to 5mb        # slim a PDF under a target, holding the quality floor
diet ./photos --to-each 500kb   # cap every image in a folder
diet checkup                    # which engines/codecs are available
```

Full usage: **[onadiet.pages.dev/docs.html](https://onadiet.pages.dev/docs.html)**.

## What this installs

The unscoped [`onadiet`](https://www.npmjs.com/package/onadiet) npm package (binary `diet`, alias `onadiet`) and its engine — pulled from the npm registry, built against Homebrew's `node`.

> **On the roadmap:** once onadiet graduates Homebrew's notability bar, it moves to `homebrew-core` and the `brew tap` step goes away — just `brew install onadiet`.

## License

The formula in this tap is [Apache-2.0](https://github.com/on-a-diet/onadiet/blob/main/LICENSE), like onadiet itself.
