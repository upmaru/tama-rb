# frozen_string_literal: true

require "json"

module Tama
  class SSEParser
    def initialize(callback)
      @callback = callback
      @buffer = +""
      @done = false
    end

    def feed(chunk)
      return if @done
      raise Error::ParseError, "SSE chunk must be a string" unless chunk.is_a?(String)

      @buffer << chunk
      consume_complete_events
      self
    end

    def finish
      process_event(@buffer) unless @done || @buffer.empty?
      @buffer.clear
      self
    end

    private

    def consume_complete_events
      while (match = @buffer.match(/\r\n\r\n|\n\n|\r\r/))
        event = @buffer.slice!(0, match.begin(0))
        @buffer.slice!(0, match[0].bytesize)
        process_event(event)
        break if @done
      end
    end

    def process_event(event)
      data = event.split(/\r\n|\n|\r/).filter_map do |line|
        next unless line.start_with?("data:")

        value = line.delete_prefix("data:")
        value = value.delete_prefix(" ")
        value
      end.join("\n")

      return if data.empty?

      if data == "[DONE]"
        @done = true
        return
      end

      @callback.call(JSON.parse(data))
    rescue JSON::ParserError => e
      raise Error::ParseError, "Malformed SSE data: #{e.message}"
    end
  end
end
