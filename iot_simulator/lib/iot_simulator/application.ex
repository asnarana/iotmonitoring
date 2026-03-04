defmodule IotSimulator.Application do
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      {Registry, keys: :unique, name: IotSimulator.DeviceRegistry},
      IotSimulator.MQTT,
      IotSimulator.DeviceSupervisor,
      IotSimulator.Subscriber
    ]

    opts = [strategy: :one_for_one, name: IotSimulator.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
