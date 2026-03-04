FROM elixir:1.15-alpine AS builder

# install hex + rebar etc
RUN apk add --no-cache git build-base

WORKDIR /app

# copy mix.exs, mix.lock first, install deps
COPY mix.exs mix.lock ./
RUN mix deps.get
RUN mix deps.compile

COPY . .

# build assets if you have any

# Final image
FROM elixir:1.15-alpine

RUN apk add --no-cache openssl inotify-tools build-base git # etc if needed

WORKDIR /app
COPY --from=builder /app ./

ENV MIX_ENV=prod

RUN mix local.hex --force
RUN mix local.rebar --force
RUN mix deps.get
RUN mix compile

# expose port
CMD ["mix", "phx.server"]
