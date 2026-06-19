require "net/http"
require "uri"

# URL 先の Web ページを表す値オブジェクト（ActiveRecord ではないが app/models に置く）。
#
#   WebPage.new("https://example.com").title # => "Example Domain"
#
# og:title → twitter:title → <title> → ホスト名 の順でタイトルを決める。
# 到達できない・HTML でない・タイムアウト等の場合もホスト名にフォールバックし、
# 例外は外へ投げない（記事の保存自体は成功させたいため）。
class WebPage
  OPEN_TIMEOUT = 5
  READ_TIMEOUT = 5
  MAX_REDIRECTS = 3
  MAX_BODY_BYTES = 1_000_000 # 1MB を超える本文は読まない
  USER_AGENT = "Mozilla/5.0 (compatible; MementoBot/1.0; +https://github.com/kimisaraz/memento)".freeze

  def initialize(url)
    @url = url
  end

  # 失敗してもホスト名（最終手段は URL 文字列）を返す。nil は返さない。
  def title
    extract_title(fetch_html(url)) || host
  rescue StandardError
    host
  end

  def host
    URI.parse(url).host || url
  rescue URI::InvalidURIError
    url
  end

  private

  attr_reader :url

  # target_url を引数で回し、@url は書き換えない（値オブジェクトとして不変に保つ）。
  def fetch_html(target_url, remaining_redirects = MAX_REDIRECTS)
    uri = URI.parse(target_url)
    return nil unless uri.is_a?(URI::HTTP) # http / https のみ

    response = Net::HTTP.start(
      uri.host, uri.port,
      use_ssl: uri.scheme == "https",
      open_timeout: OPEN_TIMEOUT,
      read_timeout: READ_TIMEOUT
    ) do |http|
      http.request_get(uri.request_uri, "User-Agent" => USER_AGENT)
    end

    case response
    when Net::HTTPRedirection
      location = response["location"]
      return nil if location.nil? || remaining_redirects <= 0

      fetch_html(URI.join(target_url, location).to_s, remaining_redirects - 1)
    when Net::HTTPSuccess
      return nil unless response.content_type&.include?("html")

      response.body&.byteslice(0, MAX_BODY_BYTES)
    end
  end

  def extract_title(html)
    return nil if html.nil?

    doc = Nokogiri::HTML(html)
    candidates = [
      doc.at('meta[property="og:title"]')&.[]("content"),
      doc.at('meta[name="twitter:title"]')&.[]("content"),
      doc.at("title")&.text
    ]
    candidates.filter_map { |c| c&.strip.presence }.first
  end
end
