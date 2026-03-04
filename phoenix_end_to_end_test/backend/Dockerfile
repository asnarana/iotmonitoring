FROM elixir:1.14-alpine AS build

RUN apk add --no-cache build-base npm git

WORKDIR /app
COPY mix.exs mix.lock ./
RUN mix deps.get dev
COPY . .
RUN MIX_ENV=prod mix compile

FROM elixir:1.14-alpine
WORKDIR /app
COPY --from=build /app ./
EXPOSE 4000

CMD ["mix", "phx.server"]