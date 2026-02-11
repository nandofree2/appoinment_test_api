class Rack::Attack
  Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new

  throttle("appointments/create/ip",
           limit: ENV.fetch("APPOINTMENTS_RATE_LIMIT", 100).to_i,
           period: ENV.fetch("APPOINTMENTS_RATE_PERIOD", 60).to_i.seconds) do |req|
    if req.path == "/appointments" && req.post?
      req.ip
    end
  end

  self.throttled_responder = lambda do |env|
    [ 429,
      { "Content-Type" => "application/json" },
      [ { error: "Too Many Requests. Please try again later." }.to_json ]
    ]
  end
end
