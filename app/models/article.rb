class Article < ApplicationRecord
  validates :url, presence: true, format: { with: %r{\Ahttps?://}i, message: "は http(s) で始まる URL を指定してください" }

  scope :recent, -> { order(created_at: :desc) }
  scope :active, -> { where(deleted_at: nil) }            # 未削除（通常の一覧）
  scope :deleted, -> { where.not(deleted_at: nil) }       # 削除済み（ゴミ箱）

  before_create :fetch_title, if: -> { title.blank? }

  # 物理削除せず、削除済みの印（deleted_at）を立てる（ソフト削除）。
  # こうすることで「削除した記事リスト」に残せる。
  def soft_delete
    update!(deleted_at: Time.current)
  end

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
