# frozen_string_literal: true

class JwtService
  ALGORITHM = "HS256"
  TTL = 24 * 60 * 60 # 24 hours

  def self.encode(payload)
    payload = payload.dup
    payload["exp"] ||= Time.now.to_i + TTL
    JWT.encode(payload, secret_key, ALGORITHM)
  end

  def self.decode(token)
    decoded, = JWT.decode(token, secret_key, true, algorithm: ALGORITHM)
    decoded
  rescue JWT::DecodeError, JWT::ExpiredSignature
    nil
  end

  def self.secret_key
    key = ENV["JWT_SECRET"].presence || Rails.application.secret_key_base # set env variables
    key = key.to_s

    # Fail fast if something is seriously wrong
    raise "JWT secret key is blank" if key.strip.empty?

    key
  end
end