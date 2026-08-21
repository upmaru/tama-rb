# frozen_string_literal: true

RSpec.describe Tama::Neural::Service do
  let(:base_url) { "https://api.example.test/api/v1/provision" }
  let(:client) { Tama::Client.new(base_url:, headers: {"Authorization" => "Bearer global"}) }

  it "gets a space through the preserved base path and exact data envelope" do
    stub = stub_request(:get, "#{base_url}/neural/spaces/my%20space")
      .with(headers: {"Authorization" => "Bearer local", "X-Request" => "one"})
      .to_return(json_response(data: {
        id: "space-1", name: "Space", slug: "my-space", type: "neural", provision_state: "active"
      }))

    space = client.neural.get_space("my space", headers: {"Authorization" => "Bearer local", "X-Request" => "one"})

    expect(space).to be_a(Tama::Neural::Space)
    expect(space.id).to eq("space-1")
    expect(stub).to have_been_requested.once
  end

  it "gets a class and percent-encodes every dynamic segment" do
    space = Tama::Neural::Space.new(id: "space/one", name: "Space", type: "neural", provision_state: "active")
    stub_request(:get, "#{base_url}/neural/spaces/space%2Fone/classes/name%3Fone")
      .to_return(json_response(data: {
        id: "class-1", space_id: "space/one", provision_state: "active", schema: {}, name: "Name", description: nil
      }))

    klass = client.neural.get_class(space, "name?one")

    expect(klass).to be_a(Tama::Neural::Klass)
    expect(klass.space_id).to eq("space/one")
  end

  it "creates an operation with its request envelope" do
    klass = Tama::Neural::Klass.new(id: "class-1", name: "Class", provision_state: "active")
    request = stub_request(:post, "#{base_url}/neural/classes/class-1/operations")
      .with(body: {operation: {chain_ids: ["chain-1"], node_type: "compute"}})
      .to_return(json_response({data: {
        id: "operation-1", current_state: "pending", class_id: "class-1", node_ids: []
      }}, status: 201))

    operation = client.neural.create_class_operation(klass, chain_ids: ["chain-1"], node_type: "compute")

    expect(operation).to be_a(Tama::Neural::Operation)
    expect(operation.current_state).to eq("pending")
    expect(request).to have_been_requested.once
  end

  it "rejects empty operation chains before making a request" do
    expect { client.neural.create_class_operation("class-1", chain_ids: []) }
      .to raise_error(Tama::Error::ValidationError, /chain_ids/)
    expect(a_request(:any, /api\.example\.test/)).not_to have_been_made
  end

  it "rejects the wrong namespace exactly by final path segment" do
    wrong = Tama::Client.new(base_url: "https://api.example.test/provision/other")

    expect { wrong.neural.get_space("space") }
      .to raise_error(Tama::Error::InvalidNamespaceError, /other/)
  end
end
