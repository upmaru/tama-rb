# frozen_string_literal: true

RSpec.describe Tama::Perception::Service do
  it "gets a chain using a space model from provision" do
    client = Tama::Client.new(base_url: "https://api.example.test/provision")
    space = Tama::Neural::Space.new(id: "space-1", name: "Space", type: "neural", provision_state: "active")
    stub_request(:get, "https://api.example.test/provision/perception/spaces/space-1/chains/my%20chain")
      .to_return(json_response(data: {
        id: "chain-1", space_id: "space-1", name: "Chain", slug: "my-chain", provision_state: "active"
      }))

    chain = client.perception.get_chain(space, "my chain")

    expect(chain).to be_a(Tama::Perception::Chain)
    expect(chain.name).to eq("Chain")
  end

  it "lists concepts with query parameters and nested generators" do
    client = Tama::Client.new(base_url: "https://api.example.test/perception")
    request = stub_request(:get, "https://api.example.test/perception/entities/entity%2F1/concepts")
      .with(query: {limit: "10", relation: "reply"})
      .to_return(json_response(data: [{
        id: "concept-1",
        relation: "reply",
        content: {text: "Hello"},
        generator: {type: "module", reference: "tama/classes/extraction", parameters: {depth: 1}}
      }]))

    concepts = client.perception.list_concepts("entity/1", query: {limit: 10, relation: "reply"})

    expect(concepts.length).to eq(1)
    expect(concepts.first.generator).to be_a(Tama::Perception::Generator)
    expect(concepts.first.generator.type).to eq(:module)
    expect(request).to have_been_requested.once
  end

  it "returns an empty array for an empty data list" do
    client = Tama::Client.new(base_url: "https://api.example.test/perception")
    stub_request(:get, /concepts/).to_return(json_response(data: []))

    expect(client.perception.list_concepts("entity")).to eq([])
  end

  it "requires query parameters to be a hash-like object" do
    client = Tama::Client.new(base_url: "https://api.example.test/perception")

    expect { client.perception.list_concepts("entity", query: "limit=10") }
      .to raise_error(Tama::Error::ValidationError, /query/)
  end

  it "rejects malformed concepts rather than inserting empty models" do
    client = Tama::Client.new(base_url: "https://api.example.test/perception")
    stub_request(:get, /concepts/).to_return(json_response(data: [{other: "bad"}]))

    expect { client.perception.list_concepts("entity") }
      .to raise_error(Tama::Error::ParseError, /required fields/)
  end

  it "enforces provision and perception namespaces independently" do
    perception = Tama::Client.new(base_url: "https://api.example.test/perception")
    provision = Tama::Client.new(base_url: "https://api.example.test/provision")

    expect { perception.perception.get_chain("space", "chain") }
      .to raise_error(Tama::Error::InvalidNamespaceError)
    expect { provision.perception.list_concepts("entity") }
      .to raise_error(Tama::Error::InvalidNamespaceError)
  end
end
