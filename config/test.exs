import Config

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :tiny_url_ex, TinyUrlExWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "z+GxIBcsRaZhRUUt+IY0s3NXcOsHXjluTHbSNXiL1gEXKsoXI+3FZ8aHmJD4anJU",
  server: false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime
