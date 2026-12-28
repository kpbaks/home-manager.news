# home-manager.news

Home Manager news is available in two formats:

- JSON Feed 1.1: <https://raw.githubusercontent.com/kpbaks/home-manager.news/main/feed.json>
- Atom: <https://raw.githubusercontent.com/kpbaks/home-manager.news/main/feed.atom>

Entries contain the news text but no individual article URLs; read them in your
feed reader. Some readers may treat the addition of titles to existing entries
as an update.

## Elfeed

Elfeed 4.0 or later is required for JSON Feed support. Add this to your Home
Manager configuration, using a nixpkgs version that provides a compatible Elfeed:

```nix
{
  programs.emacs = {
    enable = true;
    extraPackages = epkgs: [ epkgs.elfeed ];
    extraConfig = ''
      (setq elfeed-feeds
            '("https://raw.githubusercontent.com/kpbaks/home-manager.news/main/feed.json"))
    '';
  };
}
```

This sets the feed list: merge the URL into your existing `elfeed-feeds` instead
of replacing other subscriptions. After `home-manager switch`, restart Emacs, run
`M-x elfeed`, and press `G` to fetch updates (`RET` opens an entry).

## Newsraft

Add this to your Home Manager configuration:

```nix
{ pkgs, ... }:
{
  home.packages = [ pkgs.newsraft ];
  xdg.configFile."newsraft/feeds".text = ''
    https://raw.githubusercontent.com/kpbaks/home-manager.news/main/feed.json "Home Manager news"
  '';
}
```

This manages the entire Newsraft feeds file; merge any other subscriptions into
it. After `home-manager switch`, run `newsraft`, press `R` to refresh all feeds,
and press `Enter` to open a feed or entry.

## Newsboat

Add the Atom feed URL to `~/.newsboat/urls`:

```text
https://raw.githubusercontent.com/kpbaks/home-manager.news/main/feed.atom
```

Run `newsboat` and press `R` to reload all feeds.
