# frozen_string_literal: true

RSpec.describe Tama::Broadcast do
  let(:payload) do
    {
      event: {
        name: "step.updated", domain: "workflow",
        metadata: {changes: {"state" => "processing"}, comment: "Updated", parameters: {"timeout" => 300}}
      },
      step: {
        id: "step-1", current_state: "processing", index: 1, attempt: 2,
        concepts: [{id: "concept-1", relation: "input", content: {"text" => "hello"}}],
        thought: {chain: {id: "chain-1", name: "main"}, relation: "primary", index: 0},
        branch: {
          id: "branch-1", chain_id: "chain-1", current_state: "active",
          flow: {id: "flow-1", origin_entity: {id: "entity-1", current_state: "ready", identifier: "origin"}}
        }
      }
    }
  end

  it "parses the complete nested hierarchy" do
    broadcast = described_class.parse(payload)

    expect(broadcast.event).to be_a(Tama::Broadcast::Event)
    expect(broadcast.event.metadata.changes).to eq("state" => "processing")
    expect(broadcast.step.concepts.first).to be_a(Tama::Broadcast::Concept)
    expect(broadcast.step.thought.chain.name).to eq("main")
    expect(broadcast.step.branch.flow.origin_entity.identifier).to eq("origin")
  end

  it "requires top-level event and step only" do
    expect { described_class.parse({}) }.to raise_error(Tama::Error::ParseError, /event, step/)

    broadcast = described_class.parse(event: {}, step: {})
    expect(broadcast.step.concepts).to eq([])
    expect(broadcast.event.name).to be_nil
  end

  it "permits nil optional metadata fields" do
    result = described_class.parse(event: {metadata: {changes: nil, comment: nil, parameters: nil}}, step: {})

    expect(result.event.metadata.to_h.values).to all(be_nil)
  end

  it "strictly rejects invalid nested types" do
    expect { described_class.parse(event: {}, step: {concepts: "bad"}) }
      .to raise_error(Tama::Error::ParseError, /concepts/)
  end

  it "exposes every hierarchy model" do
    constants = %i[Event Metadata Step Concept Thought Chain Branch Flow OriginEntity]

    expect(constants).to all(satisfy { |name| Tama::Broadcast.const_get(name) < Data })
  end
end
