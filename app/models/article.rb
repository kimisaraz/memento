class Article < ApplicationRecord
  validates :url, presence: true, format: { with: %r{\Ahttps?://}i, message: "は http(s) で始まる URL を指定してください" }

  scope :recent, -> { order(created_at: :desc) }

  before_create :fetch_title, if: -> { title.blank? }

  # 表示用のホスト名（例: example.com）
  def host
    URI.parse(url).host || url
  rescue URI::InvalidURIError
    url
  end

  private

  def fetch_title
    self.title = WebPage.new(url).title
  end
end
