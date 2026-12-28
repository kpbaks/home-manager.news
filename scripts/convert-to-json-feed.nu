# nu-lint-ignore-file: catch_builtin_error_try, check_typed_flag_before_use
# https://www.jsonfeed.org/version/1.1/
# https://en.wikipedia.org/wiki/JSON_Feed

def main [
  news_json_file: path # Home Manager news JSON to convert
  --feed-url: string # Optional URL of the JSON feed
]: nothing -> string {

  # https://www.jsonfeed.org/version/1.1/#:~:text=below%20for%20details.-,Items,-items%20is%20an
  let items: list = open $news_json_file
  | get entries
  | each {|entry|
    {
      id: $entry.id
      date_published: $entry.time
      title: ($entry.message | lines | each { str trim } | compact --empty | first | default "Home Manager news")
      content_text: $entry.message
    }
  }
  | sort-by --reverse {|item| $item.date_published | into datetime } id

  {
    version: "https://jsonfeed.org/version/1.1"
    title: "home-manager news"
    home_page_url: "https://github.com/nix-community/home-manager"
    language: en
    items: $items
  }
  | merge (if $feed_url == null { {} } else { {feed_url: $feed_url} })
  | to json
}
