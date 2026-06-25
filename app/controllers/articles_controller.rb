class ArticlesController < ApplicationController
  def index
    @articles = Article.active.recent
    @article = Article.new
  end

  def create
    @article = Article.new(article_params)
    @article.save
    # 成功・失敗とも create.turbo_stream.erb が応答する（@article.persisted? で分岐）
  end

  # タイトルのインライン編集（Turbo Frame 内で表示↔フォームを切り替える）
  def edit
    @article = Article.find(params[:id])
  end

  def update
    @article = Article.find(params[:id])

    if @article.update(article_params)
      # 表示用パーシャル（turbo_frame を含む）を返すと、その frame だけが差し替わる
      render @article
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @article = Article.find(params[:id])
    @article.soft_delete
    # destroy.turbo_stream.erb が応答する（一覧からは remove で消える）
  end

  private

  def article_params
    params.require(:article).permit(:url, :title)
  end
end
