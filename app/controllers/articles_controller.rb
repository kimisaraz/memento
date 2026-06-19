class ArticlesController < ApplicationController
  def index
    @articles = Article.recent
    @article = Article.new
  end

  def create
    @article = Article.new(article_params)

    respond_to do |format|
      if @article.save
        format.turbo_stream
        format.html { redirect_to root_path }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("article_form", partial: "articles/form", locals: { article: @article })
        end
        format.html do
          @articles = Article.recent
          render :index, status: :unprocessable_entity
        end
      end
    end
  end

  def destroy
    @article = Article.find(params[:id])
    @article.destroy

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to root_path }
    end
  end

  private

  def article_params
    params.require(:article).permit(:url)
  end
end
