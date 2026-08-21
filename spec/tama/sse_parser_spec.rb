# frozen_string_literal: true

RSpec.describe Tama::SSEParser do
  it "buffers fragmented chunks and emits multiple events" do
    events = []
    parser = described_class.new(->(event) { events << event })

    parser.feed("data: {\"id\":")
    parser.feed("1}\n\ndata: {\"id\":2}\n\n")

    expect(events).to eq([{"id" => 1}, {"id" => 2}])
  end

  it "handles fragmented CRLF boundaries" do
    events = []
    parser = described_class.new(->(event) { events << event })

    parser.feed("data: {\"ok\":true}\r")
    parser.feed("\n\r")
    parser.feed("\n")

    expect(events).to eq([{"ok" => true}])
  end

  it "joins multiline data according to the SSE format" do
    events = []
    parser = described_class.new(->(event) { events << event })

    parser.feed("event: update\ndata: {\"text\":\ndata: \"hello\"}\n\n")

    expect(events).to eq([{"text" => "hello"}])
  end

  it "ignores comments, empty events, and everything after DONE" do
    events = []
    parser = described_class.new(->(event) { events << event })

    parser.feed(": keepalive\n\ndata:\n\ndata: [DONE]\n\ndata: {\"ignored\":true}\n\n")

    expect(events).to eq([])
  end

  it "processes a final unterminated event when finished" do
    events = []
    parser = described_class.new(->(event) { events << event })

    parser.feed("data: {\"last\":true}").finish

    expect(events).to eq([{"last" => true}])
  end

  it "raises ParseError for malformed event JSON" do
    parser = described_class.new(->(_event) {})

    expect { parser.feed("data: bad\n\n") }.to raise_error(Tama::Error::ParseError, /Malformed SSE/)
  end
end
