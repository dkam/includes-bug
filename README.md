# Rails includes + left_joins Bug Reproduction

Minimal reproduction for a Rails bug where combining `includes` with `left_joins` on an association that has a string `where` clause causes an error.

**Affected versions:** Rails 8.1.2 (and likely 7.2+)

## The problematic association

```ruby
has_one :top_comment, -> {
  joins("JOIN comment_ranks ON comment_ranks.comment_id = comments.id")
    .where("comment_ranks.post_id = posts.id")  # String where clause triggers bug
}, class_name: "Comment"
```

## Reproduction

```ruby
inc-bug(dev):001> Post.left_joins(:top_comment).to_sql
=> "SELECT \"posts\".* FROM \"posts\" LEFT OUTER JOIN \"comments\" ON \"comments\".\"post_id\" = \"posts\".\"id\" JOIN comment_ranks ON comment_ranks.comment_id = comments.id AND (comment_ranks.post_id = posts.id)"
inc-bug(dev):002> Post.left_joins(:top_comment).count
  Post Count (0.5ms)  SELECT COUNT(*) FROM "posts" LEFT OUTER JOIN "comments" ON "comments"."post_id" = "posts"."id" JOIN comment_ranks ON comment_ranks.comment_id = comments.id AND (comment_ranks.post_id = posts.id) /*application='IncBug'*/
=> 0
inc-bug(dev):003> Post.includes(:comments).left_joins(:top_comment).count
(inc-bug):3:in `<main>': undefined method `scan' for an instance of Arel::Nodes::And (NoMethodError)

        string.scan(/[a-zA-Z_][.\w]+(?=.?\.)/).map!(&:downcase) - ["raw_sql_"]
              ^^^^^
inc-bug(dev):004>
```

## Root cause

`ActiveRecord::Relation#references_eager_loaded_tables?` assumes `join.left` is always a string, but the where clause gets converted to `Arel::Nodes::And`.
