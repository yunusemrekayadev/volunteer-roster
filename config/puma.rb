size = Integer(ENV.fetch("RAILS_MAX_THREADS", 5))
threads size, size
port ENV.fetch("PORT", 3000)
