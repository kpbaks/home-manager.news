# Accept arbitrary positional values so validation controls errors.
# nu-lint-ignore: add_type_hints_arguments, positional_to_pipeline
def required-string [value, field: string, --allow-empty]: nothing -> string {
  if ($value | describe) != string {
    error make $"($field) must be a string"
  }
  if not $allow_empty and ($value | is-empty) {
    error make $"($field) must not be empty"
  }
  if $value =~ '[^\x{9}\x{A}\x{D}\x{20}-\x{D7FF}\x{E000}-\x{FFFD}\x{10000}-\x{10FFFF}]' {
    error make $"($field) contains an XML-invalid character"
  }
  $value
}

# nu-lint-ignore: add_type_hints_arguments
def http-url [value, field: string]: nothing -> string {
  let url = required-string $value $field
  if $url =~ '[\x{0}-\x{20}\x{7F}<>"{}|\\^`]' or (($url | str replace --all --regex '%[0-9A-Fa-f]{2}' '') =~ %) {
    error make $"($field) must be an absolute HTTP\(S) URL"
  }
  let parsed = try {
    $url | url parse
  } catch {
    error make $"($field) must be an absolute HTTP\(S) URL"
  }
  if $parsed.scheme not-in [http https] or ($parsed.host | is-empty) {
    error make $"($field) must be an absolute HTTP\(S) URL"
  }
  $url
}

# nu-lint-ignore: add_type_hints_arguments
def timestamp [value, field: string]: nothing -> datetime {
  let value = required-string $value $field
  if $value !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(\.[0-9]{1,9})?(Z|[+-][0-9]{2}:[0-9]{2})$' or ($value | str starts-with 0000-) or ($value | str ends-with '-00:00') {
    error make $"($field) must be an RFC 3339 timestamp with a known offset and at most 9 fractional digits"
  }
  try {
    $value | into datetime
  } catch {
    error make $"($field) is not a valid RFC 3339 timestamp"
  }
}

def text-node [tag: string, text: string]: nothing -> record {
  {
    tag: $tag
    content: [$text]
  }
}

def main [
  feed_json_file: path # JSON feed to convert
  --feed-url: string # Absolute URL of the Atom feed
]: nothing -> string {
  let self_url = if $feed_url == null {
    error make '--feed-url must be an absolute HTTP(S) URL'
  } else {
    http-url $feed_url '--feed-url'
  }
  let feed = try {
    open --raw $feed_json_file | decode utf-8 | from json --strict
  } catch {
    error make 'Could not read a valid JSON feed'
  }
  if ($feed | describe --detailed | get type) != record {
    error make 'Feed must be a JSON object'
  }
  let title = required-string $feed.title? title
  let homepage = http-url $feed.home_page_url? home_page_url
  let language = required-string $feed.language? language
  if $language !~ '^[A-Za-z]{1,8}(-[A-Za-z0-9]{1,8})*$' {
    error make 'language must be a language tag'
  }
  let items = $feed.items?
  if ($items | describe --detailed | get type) != list {
    error make 'items must be an array'
  }

  let entries = $items | enumerate | each {|row|
    let item = $row.item
    let field = $"items[($row.index)]"
    if ($item | describe --detailed | get type) != record {
      error make $"($field) must be an object"
    }
    let id = required-string $item.id? $"($field).id"
    let title = required-string $item.title? $"($field).title"
    let content = required-string $item.content_text? $"($field).content_text" --allow-empty
    let published = required-string $item.date_published? $"($field).date_published"
    let instant = timestamp $published $"($field).date_published"
    {
      id: $id
      instant: $instant
      published: $published
      xml: {
        tag: entry
        content: [
          (text-node id $"urn:home-manager-news:($id | url encode --all)")
          (text-node title $title)
          (text-node published $published)
          (text-node updated $published)
          {
            tag: content
            attributes: {type: text}
            content: [$content]
          }
        ]
      }
    }
  }
  if ($entries | get id | uniq | length) != ($entries | length) {
    error make 'items must have distinct IDs'
  }
  let updated = if ($entries | is-empty) { '1970-01-01T00:00:00Z' } else {
    $entries | sort-by instant | last | get published
  }
  let json_link = if 'feed_url' in $feed {
    let url = http-url $feed.feed_url feed_url
    [
      {
        tag: link
        attributes: {rel: alternate, type: application/feed+json, href: $url}
      }
    ]
  } else { [] }

  {
    tag: feed
    attributes: {xmlns: 'http://www.w3.org/2005/Atom', 'xml:lang': $language}
    content: [
      (text-node id $self_url)
      (text-node title $title)
      (text-node updated $updated)
      {
        tag: author
        content: [
          (text-node name 'Home Manager')
        ]
      }
      {
        tag: link
        attributes: {rel: self, href: $self_url}
      }
      {
        tag: link
        attributes: {rel: alternate, href: $homepage}
      }
      ...$json_link
      ...($entries | get xml)
    ]
  } | to xml --indent 2
}
