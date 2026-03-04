defmodule IotSimulator.Subscriber do
  use GenServer

  @client_id "iot_simulator_subscriber"
  @topic "iot/devices"

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    {:ok, _pid} =
      Tortoise.Connection.start_link(
        client_id: @client_id,
        server: {Tortoise.Transport.Tcp, host: ~c"broker.hivemq.com", port: 1883},
        handler: {IotSimulator.MQTTSubscriberHandler, []},
        subscriptions: [{@topic, 0}]
      )

    {:ok, %{}}
  end
end
