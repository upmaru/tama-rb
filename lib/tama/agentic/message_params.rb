# frozen_string_literal: true

module Tama
  module Agentic
    MessageParams = Data.define(:recipient, :klass, :identifier, :content, :index, :author, :thread) do
      def initialize(recipient:, identifier:, content:, index:, author:, thread:, klass: "user-message")
        Params.require_string!({"recipient" => recipient}, "recipient")
        Params.require_string!({"class" => klass}, "class")
        Params.require_string!({"identifier" => identifier}, "identifier")
        Params.require_string!({"content" => content}, "content")
        unless index.is_a?(Integer)
          raise Error::ValidationError.new("index is required", errors: {index: "must be an integer"})
        end
        raise Error::ValidationError, "author is invalid" unless author.is_a?(Author)
        raise Error::ValidationError, "thread is invalid" unless thread.is_a?(Thread)

        super
      end

      def self.parse(value)
        data = Params.hash(value, "message")
        new(
          recipient: data["recipient"],
          klass: data.fetch("class", "user-message"),
          identifier: data["identifier"],
          content: data["content"],
          index: data["index"],
          author: Author.parse(data["author"]),
          thread: Thread.parse(data["thread"])
        )
      end

      def to_h
        {
          "recipient" => recipient,
          "class" => klass,
          "identifier" => identifier,
          "content" => content,
          "index" => index,
          "author" => author.to_h,
          "thread" => thread.to_h
        }
      end
    end
  end
end
