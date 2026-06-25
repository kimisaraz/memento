class DeletedArticlesController < ApplicationController
  # 削除した記事リスト（ゴミ箱）。一覧とは別ページなので、
  # ここへの行き来で Turbo Drive のページ遷移が体感できる。
  def index
    @articles = Article.deleted.order(deleted_at: :desc)
  end
end
