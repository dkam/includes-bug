class CreateCommentRanks < ActiveRecord::Migration[8.1]
  def change
    create_table :comment_ranks do |t|
      t.references :comment, null: false, foreign_key: true
      t.references :post, null: false, foreign_key: true
      t.integer :rank

      t.timestamps
    end
  end
end
