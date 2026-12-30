. as $release
| .assets[] | select(.name == "ProsperoMgr.elf")
| {
    name: "Prospero Manager",
    payloads: [{
      id: "prosperomgr",
      name: "Prospero Manager",
      filename: .name,
      url: .browser_download_url,
      description: "A web-based all-in-one homebrew manager for PS5.",
      version: $release.tag_name,
      last_update: $release.published_at[:10],
      category: "Utilities & Tools",
      checksum: (.digest // error("asset has no digest") | ltrimstr("sha256:")),
      author: "maj0r",
      details_url: "https://raw.githubusercontent.com/notmaj0r/ProsperoMgr/main/README.md",
      source: "https://github.com/notmaj0r/ProsperoMgr/releases"
    }]
  }
