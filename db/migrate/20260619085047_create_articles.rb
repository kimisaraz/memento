class CreateArticles < ActiveRecord::Migration[8.1]
  def change
    create_table :articles do |t|
      t.string :url, null: false
      t.string :title

      t.timestamps
    end
  end
end
