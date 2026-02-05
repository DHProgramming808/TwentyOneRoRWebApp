class TableChannel < ApplicationCable::Channel
  def subscribed
    code = params.fetch("code").to_s.upcase
    stream_from "table:#{code}"
  end

  def unsubscribed
    # no-op
  end
end
