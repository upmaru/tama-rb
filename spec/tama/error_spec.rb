# frozen_string_literal: true

RSpec.describe "HTTP error handling" do
  let(:client) { Tama::Client.new(base_url: "https://api.example.test/provision", retries: 0) }
  let(:url) { "https://api.example.test/provision/neural/spaces/test" }

  it "maps 404 to NotFoundError" do
    stub_request(:get, url).to_return(status: 404, body: "missing")

    expect { client.neural.get_space("test") }
      .to raise_error(Tama::Error::NotFoundError) { |error| expect(error.body).to eq("missing") }
  end

  it "maps 422 and exposes API errors" do
    errors = [{"field" => "slug", "message" => "is invalid"}]
    stub_request(:get, url).to_return(json_response({errors:}, status: 422))

    expect { client.neural.get_space("test") }
      .to raise_error(Tama::Error::ValidationError) { |error| expect(error.errors).to eq(errors) }
  end

  it "maps every other non-2xx status to HTTPError with its useful body" do
    stub_request(:get, url).to_return(json_response({message: "failed"}, status: 418))

    expect { client.neural.get_space("test") }
      .to raise_error(Tama::Error::HTTPError) do |error|
        expect(error.status).to eq(418)
        expect(error.body).to eq("message" => "failed")
      end
  end

  it "accepts all 2xx statuses" do
    stub_request(:get, url).to_return(json_response({data: {
      id: "space", name: "Space", type: "neural", provision_state: "active"
    }}, status: 299))

    expect(client.neural.get_space("test").id).to eq("space")
  end

  it "raises ParseError for malformed JSON, missing data, and wrong data shape" do
    stub_request(:get, url).to_return(status: 200, body: "bad json")
    expect { client.neural.get_space("test") }.to raise_error(Tama::Error::ParseError, /Malformed JSON/)

    stub_request(:get, url).to_return(json_response(result: {}))
    expect { client.neural.get_space("test") }.to raise_error(Tama::Error::ParseError, /data key/)

    stub_request(:get, url).to_return(json_response(data: []))
    expect { client.neural.get_space("test") }.to raise_error(Tama::Error::ParseError)
  end

  it "translates Faraday transport failures" do
    connection = instance_double(Faraday::Connection)
    allow(connection).to receive(:run_request).and_raise(Faraday::TimeoutError, "timed out")
    transport_client = Tama::Client.new(base_url: "https://api.example.test/provision", connection:)

    expect { transport_client.neural.get_space("test") }
      .to raise_error(Tama::Error::TransportError) { |error| expect(error.cause).to be_a(Faraday::TimeoutError) }
  end

  it "retries configured transient responses with faraday-retry" do
    retrying_client = Tama::Client.new(base_url: "https://api.example.test/provision", retries: 2)
    request = stub_request(:get, url).to_return(
      {status: 503, body: "retry"},
      {status: 503, body: "retry"},
      json_response(data: {id: "space", name: "Space", type: "neural", provision_state: "active"})
    )

    expect(retrying_client.neural.get_space("test").id).to eq("space")
    expect(request).to have_been_requested.times(3)
  end
end
