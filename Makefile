NIX := nix --extra-experimental-features 'nix-command flakes'
NU := nu --no-config-file --no-history

.PHONY: update

update: feed.json news.json

feed.json: news.json ./scripts/convert-to-json-feed.nu
	$(NU) ./scripts/convert-to-json-feed.nu $< --feed-url https://github.com/kpbaks/home-manager.news/blob/main/$@ > $@

news.json:
	$(NIX) eval --no-write-lock-file --json .#news > $@
