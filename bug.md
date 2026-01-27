Minimal Reproduction for Rails 7.2 includes + Association Scope Bug
Models Needed

# Parent model
class Post < ApplicationRecord
  has_many :comments
end

# Child model
class Comment < ApplicationRecord
  belongs_to :post
end

# Join table (could be a view or table)
class CommentRank < ApplicationRecord
  belongs_to :comment
end

# The problematic association - a has_one :through with a scoped where clause
class Post < ApplicationRecord
  has_one :top_comment, -> {
    joins("JOIN comment_ranks ON comment_ranks.comment_id = comments.id")
      .where("comment_ranks.post_id = posts.id")  # <-- This string where clause is the trigger
  }, class_name: "Comment"
end
The Trigger

# This works fine:
Post.left_joins(:top_comment).to_sql
Post.left_joins(:top_comment).count

# This triggers the bug:
Post.includes(:comments).left_joins(:top_comment).count
Why It Fails
The .where("comment_ranks.post_id = posts.id") in the association scope gets converted to an Arel::Nodes::Grouping (or Arel::Nodes::And if using Arel)

When .includes() is added, Rails calls references_eager_loaded_tables? to decide whether to use a JOIN or separate queries

That method iterates over joins and calls tables_in_string(join.left) expecting a string

But join.left is now an Arel node (not a string), so .scan fails

Key Ingredients
An association with a scoped .where() clause that references the parent table
Using .left_joins(:that_association)
Combining with .includes(:any_association)
Calling something that triggers query building (.count, .to_a, etc.)
The bug is in Rails' ActiveRecord::Relation#references_eager_loaded_tables? method which assumes join.left is always a string when it's an Arel::Nodes::StringJoin.
