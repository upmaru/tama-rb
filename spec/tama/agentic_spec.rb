# frozen_string_literal: true

RSpec.describe Tama::Agentic::Service do
  let(:base_url) { "https://api.example.test/agentic" }
  let(:client) { Tama::Client.new(base_url:) }

  it "creates a message with defaults and parses the top-level response model" do
    request = stub_request(:post, "#{base_url}/messages")
      .with(body: {
        stream: false,
        message: {
          recipient: "user-1", class: "user-message", identifier: "message-1", content: "Hello", index: 1,
          author: {identifier: "agent-1", source: "system", class: "actor"},
          thread: {identifier: "thread-1", class: "thread"}
        }
      })
      .to_return(json_response({id: "id-1", status: "sent", message: {identifier: "message-1"}}))

    message = client.agentic.create_message(message_params)

    expect(message).to be_a(Tama::Agentic::Message)
    expect(message.status).to eq("sent")
    expect(message.message).to eq("identifier" => "message-1")
    expect(request).to have_been_requested.once
  end

  it "accepts immutable parameter models" do
    params = Tama::Agentic::MessageParams.parse(message_params)
    stub_request(:post, "#{base_url}/messages")
      .to_return(json_response(id: "id-1", identifier: "message-1", current_state: "created"))

    expect(client.agentic.create_message(params).identifier).to eq("message-1")
  end

  it "requires all message and nested fields" do
    expect { client.agentic.create_message(content: "Hello") }
      .to raise_error(Tama::Error::ValidationError)
    expect { client.agentic.create_message(message_params.merge(index: "1")) }
      .to raise_error(Tama::Error::ValidationError, /index/)
  end

  it "requires a callback or block for streaming" do
    expect { client.agentic.create_message(message_params, stream: true) }
      .to raise_error(Tama::Error::ValidationError, /callback or block/)
  end

  it "sets up a streaming request and accepts a callback" do
    connection = instance_double(Faraday::Connection)
    response = instance_double(Faraday::Response, status: 200)
    chunks = []
    allow(connection).to receive(:run_request) do |method, url, body, headers, &configuration|
      request = Struct.new(:options, :params).new(Faraday::RequestOptions.new, {})
      configuration.call(request)
      request.options.on_data.call("data: {\"part\":1}\n\ndata: [DONE]\n\n", 1, nil)
      expect(url).to eq("#{base_url}/messages")
      expect(body["stream"]).to be(true)
      expect(headers["Accept"]).to eq("text/event-stream")
      response
    end
    streaming_client = Tama::Client.new(base_url:, connection:)

    result = streaming_client.agentic.create_message(message_params, stream: true, callback: ->(event) { chunks << event })

    expect(result).to equal(response)
    expect(chunks).to eq([{"part" => 1}])
  end

  it "accepts a block as the streaming handler" do
    connection = instance_double(Faraday::Connection)
    response = instance_double(Faraday::Response, status: 204)
    allow(connection).to receive(:run_request) do |method, _url, _body, _headers, &configuration|
      request = Struct.new(:options, :params).new(Faraday::RequestOptions.new, {})
      configuration.call(request)
      request.options.on_data.call("data: {}\n\ndata: [DONE]\n\n", 1, nil)
      response
    end
    streaming_client = Tama::Client.new(base_url:, connection:)

    expect { |handler| streaming_client.agentic.create_message(message_params, stream: true, &handler) }
      .to yield_control
  end
end
