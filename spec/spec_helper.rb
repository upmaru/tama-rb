# frozen_string_literal: true

require "tama"
require "webmock/rspec"

RSpec.configure do |config|
  config.disable_monkey_patching!
  config.order = :random
  Kernel.srand config.seed
end

def json_response(data = nil, status: 200, **keywords)
  data ||= keywords
  {status:, headers: {"Content-Type" => "application/json"}, body: JSON.generate(data)}
end

def message_params
  {
    recipient: "user-1",
    identifier: "message-1",
    content: "Hello",
    index: 1,
    author: {identifier: "agent-1", source: "system"},
    thread: {identifier: "thread-1"}
  }
end
