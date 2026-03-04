defmodule IotSimulator.DeviceSupervisor do
  use Supervisor

  def start_link(_opts) do
    Supervisor.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @impl true
  def init(:ok) do
    children =
      for id <- 1..100 do
        %{
          id: {:device, id},
          start: {IotSimulator.Device, :start_link, [id]},
          restart: :permanent,
          type: :worker
        }
      end

    Supervisor.init(children, strategy: :one_for_one)
  end
end
