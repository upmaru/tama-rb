# frozen_string_literal: true

RSpec.describe "Tama models" do
  it "parses every neural, memory, and perception response model" do
    space = Tama::Neural::Space.parse(id: "s", name: "Space", slug: "space", type: "neural", provision_state: "active")
    klass = Tama::Neural::Klass.parse(id: "k", space_id: "s", provision_state: "active", schema: {}, name: "K", description: "D")
    operation = Tama::Neural::Operation.parse(id: "o", current_state: "pending", class_id: "k", node_ids: ["n"])
    entity = Tama::Memory::Entity.parse(id: "e", class_id: "k", current_state: "active", identifier: "entity")
    chain = Tama::Perception::Chain.parse(id: "c", space_id: "s", name: "Chain", slug: "chain", provision_state: "active")

    expect([space, klass, operation, entity, chain]).to all(be_a(Data))
    expect([space, klass, operation, entity, chain]).to all(be_frozen)
  end

  it "parses JSON strings and ignores unknown response keys" do
    space = Tama::Neural::Space.parse('{"id":"s","name":"Space","type":"neural","provision_state":"active","extra":true}')

    expect(space.id).to eq("s")
    expect(space.to_h).not_to have_key(:extra)
  end

  it "rejects malformed JSON, missing required values, and invalid types" do
    expect { Tama::Neural::Space.parse("bad") }.to raise_error(Tama::Error::ParseError)
    expect { Tama::Neural::Space.parse(name: "Space") }.to raise_error(Tama::Error::ParseError, /required/)
    expect do
      Tama::Neural::Space.parse(name: "Space", type: "neural", provision_state: 1)
    end.to raise_error(Tama::Error::ParseError, /invalid type/)
  end

  it "validates generator enums and required nested values" do
    expect do
      Tama::Perception::Generator.parse(type: "other", reference: "ref", parameters: {})
    end.to raise_error(Tama::Error::ParseError, /model or module/)
    expect do
      Tama::Perception::Concept.parse(id: "c", relation: "reply", content: {}, generator: {type: "model"})
    end.to raise_error(Tama::Error::ParseError)
  end

  it "parses concept lists directly" do
    concepts = Tama::Perception::Concept.parse([
      {id: "c", relation: "reply", content: {}, generator: {type: "model", reference: "m", parameters: {}}}
    ])

    expect(concepts.first.generator.type).to eq(:model)
  end

  it "rejects unknown constructor attributes" do
    expect { Tama::Neural::Space.new(other: true) }.to raise_error(Tama::Error::ValidationError, /Unknown/)
  end

  it "validates direct model construction and collection element types" do
    expect { Tama::Neural::Space.new(name: "Space", type: "neural") }
      .to raise_error(Tama::Error::ValidationError, /required/)
    expect do
      Tama::Neural::Operation.parse(current_state: "pending", class_id: "class", node_ids: [1])
    end.to raise_error(Tama::Error::ParseError, /node_ids/)
  end
end
