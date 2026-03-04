defmodule IotSimulator.MQTT do
  use GenServer

  @client_id "iot_simulator_publisher"

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    {:ok, _pid} =
      Tortoise.Connection.start_link(
        client_id: @client_id,
        server: {Tortoise.Transport.Tcp, host: ~c"broker.hivemq.com", port: 1883},
        handler: {Tortoise.Handler.Logger, []},
        subscriptions: []
      )

    {:ok, %{}}
  end

  def publish(topic, payload) do
    Tortoise.publish(@client_id, topic, payload, qos: 0)
  end
end
