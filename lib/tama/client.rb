# frozen_string_literal: true

module Tama
  class Client
    DEFAULT_TIMEOUT = 300
    DEFAULT_RETRIES = 2

    attr_reader :neural, :memory, :perception, :agentic, :connection

    def initialize(base_url:, headers: {}, timeout: DEFAULT_TIMEOUT, retries: DEFAULT_RETRIES, connection: nil)
      http = HTTP.new(base_url:, headers:, timeout:, retries:, connection:)
      @connection = http.connection
      @neural = Neural::Service.new(http)
      @memory = Memory::Service.new(http)
      @perception = Perception::Service.new(http)
      @agentic = Agentic::Service.new(http)
      freeze
    end
  end
end
