NIX := nix --extra-experimental-features 'nix-command flakes'
NU  := nu --no-config-file --no-history

# Added to satisfy `mbake format Makefile`
.SUFFIXES: .github/workflows/actions.lock

.PHONY: update

update: feed.json feed.atom

feed.json: news.json ./scripts/convert-to-json-feed.nu
	$(NU) ./scripts/convert-to-json-feed.nu $< --feed-url https://raw.githubusercontent.com/kpbaks/home-manager.news/main/$@ > $@

feed.atom: feed.json ./scripts/convert-to-atom.nu
	$(NU) ./scripts/convert-to-atom.nu $< --feed-url https://raw.githubusercontent.com/kpbaks/home-manager.news/main/$@ > $@

.INTERMEDIATE: news.json
news.json:
	$(NIX) eval --no-write-lock-file --json .#news > $@

.github/workflows/actions.lock:
	# NOTE: `nix develop --command gh actions-lock` does not work,
	# so we have to run the program directly
	gh-actions-lock
