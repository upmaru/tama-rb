# frozen_string_literal: true

RSpec.describe Tama::Memory::Service do
  let(:base_url) { "https://api.example.test/ingest" }
  let(:client) { Tama::Client.new(base_url:) }

  it "creates an entity with the default record validation flag" do
    request = stub_request(:post, "#{base_url}/memory/classes/class%2F1/entities")
      .with(body: {entity: {identifier: "entity-1", record: {name: "Test"}, validate_record: true}})
      .to_return(json_response({data: {
        id: "entity-1", class_id: "class/1", current_state: "active", identifier: "entity-1"
      }}, status: 202))

    entity = client.memory.create_entity("class/1", identifier: "entity-1", record: {name: "Test"})

    expect(entity).to be_a(Tama::Memory::Entity)
    expect(entity.identifier).to eq("entity-1")
    expect(request).to have_been_requested.once
  end

  it "preserves an explicit false validation flag" do
    stub_request(:post, "#{base_url}/memory/classes/class-1/entities")
      .with(body: {entity: {identifier: "entity-1", record: {}, validate_record: false}})
      .to_return(json_response(data: {
        id: "entity-1", class_id: "class-1", current_state: "active", identifier: "entity-1"
      }))

    result = client.memory.create_entity("class-1", identifier: "entity-1", record: {}, validate_record: false)

    expect(result.id).to eq("entity-1")
  end

  it "strictly validates entity parameters and path IDs" do
    expect { client.memory.create_entity("class-1", identifier: "entity", record: "bad") }
      .to raise_error(Tama::Error::ValidationError, /record/)
    expect { client.memory.create_entity(nil, identifier: "entity", record: {}) }
      .to raise_error(Tama::Error::ValidationError, /class_id/)
  end

  it "requires the ingest namespace" do
    wrong = Tama::Client.new(base_url: "https://api.example.test/provision")

    expect { wrong.memory.create_entity("class", identifier: "entity", record: {}) }
      .to raise_error(Tama::Error::InvalidNamespaceError)
  end
end
