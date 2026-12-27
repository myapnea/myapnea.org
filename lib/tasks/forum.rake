# frozen_string_literal: true

require "csv"
require "tempfile"

namespace :forum do
  desc "Export Forum to CSV"
  task export: :environment do
    # Keep timestamped posts private and replace the export only when complete.
    Tempfile.create(["forum", ".csv"], "tmp") do |file|
      csv = CSV.new(file.binmode)
      csv << %w(TopicID Type UserName Text Replies Views CreatedAt)
      Topic.current.each do |topic|
        csv << [
          topic.id,
          "Topic",
          topic.user.username,
          topic.title.downcase.tr("\n", " "),
          topic.replies.current.count,
          topic.view_count,
          topic.created_at.iso8601
        ]
        topic.replies.current.each do |reply|
          csv << [
            topic.id,
            "Reply",
            reply.user.username,
            reply.description.downcase.tr("\n", " "),
            nil,
            nil,
            reply.created_at.iso8601
          ]
        end
      end
      file.close
      File.rename(file.path, "tmp/forum.csv")
    end
    puts "Created tmp/forum.csv"
  end
end
