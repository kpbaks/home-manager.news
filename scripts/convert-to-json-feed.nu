# nu-lint-ignore-file: catch_builtin_error_try, check_typed_flag_before_use
# https://www.jsonfeed.org/version/1.1/
# https://en.wikipedia.org/wiki/JSON_Feed

def main [news_json_file: path, --feed-url: string]: nothing -> string {
  # https://www.jsonfeed.org/version/1.1/#:~:text=below%20for%20details.-,Items,-items%20is%20an
  let items: list = open $news_json_file
  | get entries
  | each {|entry|
    {
      id: $entry.id
      date_published: $entry.time
      summary: $entry.message
      content_text: $entry.message
    }
  }

  {
    version: "https://jsonfeed.org/version/1.1"
    title: "home-manager news"
    home_page_url: "https://github.com/nix-community/home-manager"
    feed_url: $feed_url
    language: en
    items: $items
  }
  | to json
}
