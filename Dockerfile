FROM ruby:3.4.13-slim-bookworm AS base
WORKDIR /app
RUN apt-get update -qq && apt-get install -y --no-install-recommends libpq5 curl \
    && rm -rf /var/lib/apt/lists/*

FROM base AS build
RUN apt-get update -qq && apt-get install -y --no-install-recommends build-essential libpq-dev \
    && rm -rf /var/lib/apt/lists/*
COPY Gemfile Gemfile.lock ./
ENV BUNDLE_FROZEN=true
RUN bundle install
COPY . .
RUN SECRET_KEY_BASE_DUMMY=1 RAILS_ENV=production bundle exec rails assets:precompile

FROM base AS runtime
ENV RAILS_ENV=production BUNDLE_FROZEN=true
COPY --from=build /usr/local/bundle /usr/local/bundle
RUN adduser --system --group --uid 10001 --home /app --no-create-home roster \
    && mkdir -p /app/log && chown roster:roster /app /app/log
COPY --from=build --chown=roster:roster /app /app
USER 10001
EXPOSE 3000
CMD ["bundle", "exec", "puma", "-C", "config/puma.rb"]
