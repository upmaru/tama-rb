# frozen_string_literal: true

RSpec.describe Tama::Client do
  it "builds all services and exposes its connection" do
    client = described_class.new(base_url: "https://api.example.test/provision")

    expect(client.neural).to be_a(Tama::Neural::Service)
    expect(client.memory).to be_a(Tama::Memory::Service)
    expect(client.perception).to be_a(Tama::Perception::Service)
    expect(client.agentic).to be_a(Tama::Agentic::Service)
    expect(client.connection).to be_a(Faraday::Connection)
  end

  it "rejects malformed and non-HTTP base URLs" do
    expect { described_class.new(base_url: "not-a-url") }
      .to raise_error(Tama::Error::ConfigurationError)
    expect { described_class.new(base_url: "ftp://example.test/provision") }
      .to raise_error(Tama::Error::ConfigurationError)
    expect { described_class.new(base_url: "http://") }
      .to raise_error(Tama::Error::ConfigurationError)
    expect { described_class.new(base_url: "http://example.test:99999/provision") }
      .to raise_error(Tama::Error::ConfigurationError, /port/)
  end

  it "validates timeout and retry configuration" do
    expect { described_class.new(base_url: "https://example.test/provision", timeout: 0) }
      .to raise_error(Tama::Error::ConfigurationError, /timeout/)
    expect { described_class.new(base_url: "https://example.test/provision", retries: -1) }
      .to raise_error(Tama::Error::ConfigurationError, /retries/)
  end

  it "allows an injected Faraday connection" do
    connection = Faraday.new { |builder| builder.adapter :test, Faraday::Adapter::Test::Stubs.new }
    client = described_class.new(base_url: "https://example.test/provision", connection:)

    expect(client.connection).to equal(connection)
  end

  it "applies a per-request timeout to an injected connection" do
    connection = instance_double(Faraday::Connection)
    response = instance_double(Faraday::Response, status: 200, body: JSON.generate(data: {
      id: "space", name: "Space", type: "neural", provision_state: "active"
    }))
    allow(connection).to receive(:run_request) do |_method, _url, _body, _headers, &configuration|
      request = Struct.new(:options, :params).new(Faraday::RequestOptions.new, {})
      configuration.call(request)
      expect(request.options.timeout).to eq(12)
      response
    end
    client = described_class.new(base_url: "https://example.test/provision", connection:)

    expect(client.neural.get_space("space", timeout: 12).id).to eq("space")
  end

  it "requires a final namespace path segment when an operation is called" do
    client = described_class.new(base_url: "https://example.test")

    expect { client.neural.get_space("space") }
      .to raise_error(Tama::Error::ConfigurationError, /namespace/)
  end
end
