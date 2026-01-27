class Post < ApplicationRecord
  has_many :comments

  # The problematic association - a has_one with a scoped where clause referencing the parent table
  has_one :top_comment, -> {
    joins("JOIN comment_ranks ON comment_ranks.comment_id = comments.id")
      .where("comment_ranks.post_id = posts.id")
  }, class_name: "Comment"
end
