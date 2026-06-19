# あとで読むサンプル記事。モバイルでスクロールが発生するくらいの件数を投入する。
# URL を渡すだけでよい（タイトルは Article の before_create が取得する）。
# find_or_create_by! なので、繰り返し実行しても重複しない。

urls = [
  "https://rubyonrails.org/",
  "https://guides.rubyonrails.org/",
  "https://world.hey.com/dhh",
  "https://37signals.com/",
  "https://basecamp.com/",
  "https://hotwired.dev/",
  "https://turbo.hotwired.dev/handbook/introduction",
  "https://stimulus.hotwired.dev/handbook/introduction",
  "https://native.hotwired.dev/",
  "https://www.ruby-lang.org/ja/",
  "https://github.com/",
  "https://developer.mozilla.org/ja/",
  "https://web.dev/",
  "https://news.ycombinator.com/",
  "https://stackoverflow.com/",
  "https://tailwindcss.com/",
  "https://redis.io/",
  "https://www.postgresql.org/",
  "https://sqlite.org/index.html",
  "https://kamal-deploy.org/",
  "https://www.cloudflare.com/",
  "https://en.wikipedia.org/wiki/Ruby_(programming_language)"
]

urls.each do |url|
  article = Article.find_or_create_by!(url:)
  puts "  #{article.title} (#{article.host})"
end

puts "Articles: #{Article.count} 件"
