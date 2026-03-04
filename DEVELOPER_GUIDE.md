# Developer's Guide

## Table of Contents

1. [Overview](#overview)
2. [Development Environment Setup](#development-environment-setup)
3. [Installation](#installation)
4. [Running the Application](#running-the-application)
5. [Running Tests](#running-tests)
6. [Project Structure](#project-structure)
7. [Common Development Tasks](#common-development-tasks)
8. [Extension Points](#extension-points)
9. [Build and Deployment](#build-and-deployment)
10. [Troubleshooting](#troubleshooting)

---

## Overview

This project is a Phoenix LiveView application for simulating and monitoring IoT devices. It consists of:

- **Phoenix Application** (`app/`): Main web application with LiveView UI
- **IoT Simulator** (`iot_simulator/`): Elixir application that simulates IoT devices
- **MQTT Broker**: Eclipse Mosquitto for message queuing
- **PostgreSQL**: Database for persistence

The system uses MQTT for real-time communication between the Phoenix app and IoT simulators, with Phoenix PubSub for internal message broadcasting.

---

## Development Environment Setup

### Prerequisites

#### Required Software

1. **Docker Desktop** (Windows/Mac) or **Docker Engine** (Linux)
   - Version 20.10 or later
   - Download from: https://www.docker.com/products/docker-desktop

2. **Git**
   - Version 2.30 or later
   - Download from: https://git-scm.com/downloads

#### Optional (for Local Development)

1. **Elixir** (1.15 or later)
   - Installation: https://elixir-lang.org/install.html
   - Required for running tests and development outside Docker

2. **PostgreSQL** (14 or later)
   - Only needed if running database operations locally
   - Download from: https://www.postgresql.org/download/

### Operating System Specific Setup

#### Windows

1. Install Docker Desktop from https://www.docker.com/products/docker-desktop
2. Ensure WSL 2 is enabled (Docker Desktop will prompt if needed)
3. Install Git for Windows
4. Clone the repository:
   ```bash
   git clone <repository-url>
   cd 2025Fall-Team13-Mann-Hummel
   ```

#### macOS

1. Install Docker Desktop from https://www.docker.com/products/docker-desktop
2. Install Git (usually pre-installed, or via Homebrew: `brew install git`)
3. Clone the repository:
   ```bash
   git clone <repository-url>
   cd 2025Fall-Team13-Mann-Hummel
   ```

#### Linux

1. Install Docker Engine:
   ```bash
   # Ubuntu/Debian
   sudo apt-get update
   sudo apt-get install docker.io docker-compose
   sudo systemctl start docker
   sudo systemctl enable docker
   sudo usermod -aG docker $USER
   # Log out and back in for group changes to take effect
   ```

2. Install Git:
   ```bash
   sudo apt-get install git
   ```

3. Clone the repository:
   ```bash
   git clone <repository-url>
   cd 2025Fall-Team13-Mann-Hummel
   ```

---

## Installation

### Automated Setup (Recommended)

The project uses Docker Compose for automated setup. All dependencies are containerized.

1. **Create environment file**:
   ```bash
   # In the project root directory
   echo "MQTT_HOST=mqtt-broker" > .env
   echo "MQTT_PORT=1883" >> .env
   ```

2. **Start all services**:
   ```bash
   docker compose up --build -d
   ```

3. **Wait for services to initialize** (30-60 seconds), then run migrations:
   ```bash
   docker exec -it phoenix-unified-app mix ecto.migrate
   ```

4. **Seed the database**:
   ```bash
   docker exec -it phoenix-unified-app mix run priv/repo/seeds.exs
   ```

### Manual Setup (Local Development)

If you prefer to run the application locally without Docker:

1. **Install Elixir dependencies**:
   ```bash
   cd app
   mix deps.get
   mix deps.compile
   ```

2. **Setup assets**:
   ```bash
   mix assets.setup
   mix assets.build
   ```

3. **Configure database**:
   - Update `config/dev.exs` with your PostgreSQL credentials
   - Create and migrate database:
     ```bash
     mix ecto.create
     mix ecto.migrate
     mix run priv/repo/seeds.exs
     ```

4. **Start Phoenix server**:
   ```bash
   mix phx.server
   ```

---

## Running the Application

### Using Docker (Recommended)

1. **Start all services**:
   ```bash
   docker compose up -d
   ```

2. **Access the application**:
   - Web UI: http://localhost:4000
   - Default login: `admin` / `123`

3. **View logs**:
   ```bash
   # All services
   docker compose logs -f
   
   # Phoenix app only
   docker logs -f phoenix-unified-app
   
   # IoT Simulator only
   docker logs -f <simulation-container-name>
   ```

4. **Stop services**:
   ```bash
   docker compose down
   ```

### Local Development

1. **Start PostgreSQL and MQTT broker** (if not using Docker):
   - PostgreSQL: `pg_ctl start` (or use system service)
   - MQTT: Use Docker for MQTT broker: `docker run -p 1883:1883 eclipse-mosquitto`

2. **Start Phoenix server**:
   ```bash
   cd app
   mix phx.server
   ```

3. **Access**: http://localhost:4000

### Running IoT Simulator Separately

The IoT simulator runs in separate Docker containers when simulations are started. To run it manually:

```bash
cd iot_simulator
mix deps.get
mix compile
SIMULATION_ID=test_sim mix run --no-halt
```

---

## Running Tests

### Using Docker

```bash
# Run all tests
docker exec -it phoenix-unified-app mix test

# Run specific test file
docker exec -it phoenix-unified-app mix test test/app_backend/simulations_test.exs

# Run tests with coverage
docker exec -it phoenix-unified-app mix test --cover

# Run only failed tests
docker exec -it phoenix-unified-app mix test --failed
```

### Local Development

```bash
cd app

# Run all tests
mix test

# Run specific test file
mix test test/app_backend/simulations_test.exs

# Run tests in watch mode (requires file watcher)
mix test.watch

# Run with coverage
mix test --cover
```

### Test Structure

- **Unit Tests**: `test/app_backend/` - Test business logic modules
- **Integration Tests**: `test/app_web/` - Test web layer (controllers, LiveViews)
- **Test Support**: `test/support/` - Test helpers and fixtures

### Pre-commit Checks

The project includes a `precommit` alias that runs before committing:

```bash
docker exec -it phoenix-unified-app mix precommit
```

This runs:
- Compilation with warnings as errors
- Code formatting check
- All tests
- Dependency cleanup check

---

## Project Structure

### Directory Layout

```
2025Fall-Team13-Mann-Hummel/
├── app/                          # Phoenix application
│   ├── lib/
│   │   ├── app_backend/          # Business logic
│   │   │   ├── accounts/         # User authentication
│   │   │   ├── devices/          # Device models and management
│   │   │   ├── mqtt/             # MQTT client (publisher/subscriber)
│   │   │   ├── simulations/      # Simulation state management
│   │   │   └── system_metrics.ex # CPU/RAM monitoring
│   │   └── app_web/              # Web layer
│   │       ├── live/             # LiveView modules
│   │       │   ├── device_control_live/    # Device telemetry page
│   │       │   ├── simulation_management_live/  # Simulation list page
│   │       │   └── performance_live.ex    # Performance dashboard
│   │       ├── controllers/      # Traditional controllers
│   │       ├── components/       # Reusable components
│   │       └── router.ex        # Route definitions
│   ├── assets/                   # Frontend assets
│   │   ├── css/                  # Stylesheets
│   │   ├── js/                   # JavaScript
│   │   └── vendor/               # Third-party JS
│   ├── config/                   # Configuration files
│   ├── priv/
│   │   └── repo/
│   │       ├── migrations/       # Database migrations
│   │       └── seeds.exs       # Seed data
│   └── test/                     # Test files
├── iot_simulator/                # IoT device simulator
│   └── lib/
│       └── iot_simulator/
│           ├── device.ex         # Individual device GenServer
│           ├── device_manager.ex # Device lifecycle management
│           ├── models/           # Device model configurations
│           └── mqtt/             # MQTT client for simulator
├── mqtt-broker/                  # MQTT broker configuration
├── compose.yml                   # Docker Compose configuration
└── README.md                     # Project overview
```

### Key Files and Modules

#### Backend Modules

- **`AppBackend.Simulations`** (`app/lib/app_backend/simulations/simulations.ex`)
  - CRUD operations for simulations
  - Database queries and updates

- **`AppBackend.Simulations.SimulationState`** (`app/lib/app_backend/simulations/simulation_state.ex`)
  - GenServer managing in-memory state for running simulations
  - Processes MQTT messages from IoT simulators
  - Broadcasts updates via Phoenix PubSub

- **`AppBackend.MQTT.Publisher`** (`app/lib/app_backend/mqtt/publisher.ex`)
  - Publishes commands to IoT simulators
  - Handles device count updates

- **`AppBackend.MQTT.Subscriber`** (`app/lib/app_backend/mqtt/subscriber.ex`)
  - Subscribes to IoT simulator status messages
  - Routes messages to appropriate handlers

- **`AppBackend.SystemMetrics`** (`app/lib/app_backend/system_metrics.ex`)
  - Monitors CPU and RAM utilization
  - Reads from `/proc/stat` and `/proc/meminfo`

#### Web Modules

- **`AppWeb.Router`** (`app/lib/app_web/router.ex`)
  - Defines all routes and pipelines
  - Authentication and authorization

- **`AppWeb.DeviceControlLive`** (`app/lib/app_web/live/device_control_live/`)
  - Real-time device telemetry display
  - Device management (add/remove)

- **`AppWeb.SimulationManagementLive`** (`app/lib/app_web/live/simulation_management_live/`)
  - Simulation CRUD operations
  - Start/stop simulation controls

- **`AppWeb.PerformanceLive`** (`app/lib/app_web/live/performance_live.ex`)
  - CPU/RAM utilization dashboard
  - Real-time charting with SVG

#### Database Schemas

- **`AppBackend.Accounts.User`** (`app/lib/app_backend/accounts/user.ex`)
  - User authentication schema
  - Password hashing

- **`AppBackend.Simulations.Simulation`** (`app/lib/app_backend/simulations/simulation.ex`)
  - Simulation data model
  - Stores device model quantities

- **`AppBackend.Devices.DeviceModel`** (`app/lib/app_backend/devices/device_model.ex`)
  - Device model definitions
  - Device type configurations

---

## Common Development Tasks

### Adding a New Database Table

1. **Generate migration**:
   ```bash
   docker exec -it phoenix-unified-app mix ecto.gen.migration create_your_table
   ```

2. **Edit migration file** (`app/priv/repo/migrations/YYYYMMDDHHMMSS_create_your_table.exs`):
   ```elixir
   defmodule AppBackend.Repo.Migrations.CreateYourTable do
     use Ecto.Migration

     def change do
       create table(:your_table) do
         add :name, :string
         add :description, :text
         add :user_id, references(:users, on_delete: :delete_all)

         timestamps()
       end

       create index(:your_table, [:user_id])
     end
   end
   ```

3. **Create schema module** (`app/lib/app_backend/your_module/your_schema.ex`):
   ```elixir
   defmodule AppBackend.YourModule.YourSchema do
     use Ecto.Schema
     import Ecto.Changeset

     schema "your_table" do
       field :name, :string
       field :description, :string
       belongs_to :user, AppBackend.Accounts.User

       timestamps()
     end

     def changeset(your_schema, attrs) do
       your_schema
       |> cast(attrs, [:name, :description, :user_id])
       |> validate_required([:name])
     end
   end
   ```

4. **Create context module** (`app/lib/app_backend/your_module.ex`):
   ```elixir
   defmodule AppBackend.YourModule do
     import Ecto.Query
     alias AppBackend.Repo
     alias AppBackend.YourModule.YourSchema

     def create_your_schema(attrs) do
       %YourSchema{}
       |> YourSchema.changeset(attrs)
       |> Repo.insert()
     end

     def get_your_schema(id), do: Repo.get(YourSchema, id)
     def list_your_schemas, do: Repo.all(YourSchema)
   end
   ```

5. **Run migration**:
   ```bash
   docker exec -it phoenix-unified-app mix ecto.migrate
   ```

### Adding a New LiveView Page

1. **Create LiveView module** (`app/lib/app_web/live/your_page_live.ex`):
   ```elixir
   defmodule AppWeb.YourPageLive do
     use AppWeb, :live_view

     @impl true
     def mount(_params, _session, socket) do
       {:ok, assign(socket, page_title: "Your Page")}
     end

     @impl true
     def render(assigns) do
       ~H"""
       <Layouts.app flash={@flash} current_scope={:user}>
         <div class="container mx-auto p-4">
           <h1><%= @page_title %></h1>
         </div>
       </Layouts.app>
       """
     end
   end
   ```

2. **Add route** (`app/lib/app_web/router.ex`):
   ```elixir
   scope "/", AppWeb do
     pipe_through [:browser, :auth]

     live "/your-page", YourPageLive
   end
   ```

3. **Access at**: http://localhost:4000/your-page

### Adding a New REST API Endpoint

1. **Create controller** (`app/lib/app_web/controllers/your_controller.ex`):
   ```elixir
   defmodule AppWeb.YourController do
     use AppWeb, :controller

     def index(conn, _params) do
       data = AppBackend.YourModule.list_your_schemas()
       json(conn, data)
     end

     def create(conn, %{"name" => name}) do
       case AppBackend.YourModule.create_your_schema(%{name: name}) do
         {:ok, schema} -> json(conn, schema)
         {:error, changeset} -> 
           conn
           |> put_status(:unprocessable_entity)
           |> json(%{errors: changeset.errors})
       end
     end
   end
   ```

2. **Add route** (`app/lib/app_web/router.ex`):
   ```elixir
   scope "/api", AppWeb do
     pipe_through :api

     get "/your-resource", YourController, :index
     post "/your-resource", YourController, :create
   end
   ```

3. **Create API pipeline** (if not exists):
   ```elixir
   pipeline :api do
     plug :accepts, ["json"]
   end
   ```

### Adding a New Device Model Type

1. **Add device model configuration** (`app/priv/repo/seeds.exs`):
   ```elixir
   AppBackend.Devices.create_device_model(%{
     name: "Temperature Sensor",
     device_type: "temp_sensor_001",
     default_frequency: 30,
     unit: "°C",
     description: "Measures ambient temperature"
   })
   ```

2. **Add model config** (`iot_simulator/lib/iot_simulator/models/model_configs.ex`):
   ```elixir
   @profiles %{
     # ... existing profiles ...
     "temp_sensor_001" => %{
       amplitude: 10,
       frequency: 0.1,
       offset: 22,
       noise_amplitude: 1.0,
       decimals: 1,
       unit: "units"
     }
   }
   ```

3. **Update UI** to include new device type in forms:
   - `app/lib/app_web/live/simulation_management_live/` - Add to creation form
   - `app/lib/app_web/live/device_control_live/` - Add to add devices modal

### Adding a New MQTT Topic

1. **Define topic** (`app/lib/app_backend/mqtt/topic_manager.ex`):
   ```elixir
   def your_topic(sim_id), do: "iot/your_topic/#{sim_id}"
   ```

2. **Subscribe** (`app/lib/app_backend/mqtt/subscriber.ex`):
   ```elixir
   def init(_) do
     # ... existing subscriptions ...
     {:ok, _} = Tortoise.Supervisor.start_child(
       name: :your_subscriber,
       handler: {AppBackend.MQTT.SubscriberHandler, []},
       server: {Tortoise.Transport.Tcp, host: mqtt_host(), port: mqtt_port()},
       subscriptions: [
         {TopicManager.your_topic("+"), qos: 1}
       ]
     )
   end
   ```

3. **Handle messages** (`app/lib/app_backend/mqtt/subscriber_handler.ex`):
   ```elixir
   def handle_message(["iot", "your_topic", sim_id], payload, state) do
     # Process message
     {:ok, state}
   end
   ```

### Modifying Database Schema

1. **Create migration**:
   ```bash
   docker exec -it phoenix-unified-app mix ecto.gen.migration add_field_to_table
   ```

2. **Edit migration**:
   ```elixir
   defmodule AppBackend.Repo.Migrations.AddFieldToTable do
     use Ecto.Migration

     def change do
       alter table(:simulations) do
         add :new_field, :string
       end
     end
   end
   ```

3. **Update schema** (`app/lib/app_backend/simulations/simulation.ex`):
   ```elixir
   schema "simulations" do
     field :name, :string
     field :new_field, :string  # Add this
     # ... other fields
   end
   ```

4. **Update changeset**:
   ```elixir
   def changeset(simulation, attrs) do
     simulation
     |> cast(attrs, [:name, :new_field, ...])  # Add :new_field
     |> validate_required([:name])
   end
   ```

5. **Run migration**:
   ```bash
   docker exec -it phoenix-unified-app mix ecto.migrate
   ```

---

## Extension Points

### Adding Custom Device Attributes

The system is designed to support custom device attributes through the `ModelConfigs` module.

**Location**: `iot_simulator/lib/iot_simulator/models/model_configs.ex`

**Example Extension**:
```elixir
@profiles %{
  "custom_sensor_001" => %{
    amplitude: 25,
    frequency: 0.15,
    offset: 50,
    noise_amplitude: 2.5,
    decimals: 2,
    unit: "units",
    # Add custom fields
    min_value: 0,
    max_value: 100,
    alert_threshold: 80
  }
}
```

### Extending Simulation State

The `SimulationState` GenServer can be extended to track additional metrics.

**Location**: `app/lib/app_backend/simulations/simulation_state.ex`

**Example**: Add custom metric tracking:
```elixir
def handle_info({:custom_metric, data}, state) do
  # Process custom metric
  updated_state = %{state | custom_metrics: [data | state.custom_metrics]}
  {:noreply, updated_state}
end
```

### Adding New Chart Types

The performance dashboard uses SVG for charting. New chart types can be added by:

1. **Adding data collection** in `PerformanceLive`:
   ```elixir
   def handle_info(:poll_metrics, socket) do
     # ... existing metrics ...
     custom_metric = SystemMetrics.get_custom_metric()
     {:noreply, assign(socket, custom_metric: custom_metric)}
   end
   ```

2. **Adding SVG rendering** in the template:
   ```heex
   <svg viewBox="0 0 600 240">
     <polyline points={chart_points(@custom_metric_samples, 600, 200)} />
   </svg>
   ```

### Custom Authentication Providers

The authentication system can be extended to support OAuth or other providers.

**Location**: `app/lib/app_backend/accounts/accounts.ex`

**Example**: Add OAuth provider:
```elixir
def authenticate_with_oauth(provider, token) do
  # Verify token with provider
  # Create or find user
  # Return user
end
```

### MQTT Message Processing Pipeline

Custom message processors can be added to the MQTT subscriber handler.

**Location**: `app/lib/app_backend/mqtt/subscriber_handler.ex`

**Example**: Add message transformation:
```elixir
def handle_message(topic, payload, state) do
  transformed = transform_message(payload)
  # Process transformed message
end

defp transform_message(payload) do
  # Custom transformation logic
end
```

---

## Build and Deployment

### Building the Application

#### Using Docker (Production Build)

```bash
# Build all services
docker compose build

# Build specific service
docker compose build phoenix-app
```

#### Local Build

```bash
cd app

# Install dependencies
mix deps.get

# Compile application
mix compile

# Build assets
mix assets.deploy
```

### Asset Compilation

Assets are compiled using esbuild (JavaScript) and Tailwind (CSS).

**Build commands**:
```bash
# Development build
mix assets.build

# Production build (minified)
mix assets.deploy
```

**Manual asset compilation**:
```bash
# JavaScript
cd assets
npx esbuild js/app.js --bundle --outdir=../priv/static/assets

# CSS
npx tailwindcss --input=css/app.css --output=../priv/static/assets/css/app.css --minify
```

### Database Migrations

**Run migrations**:
```bash
docker exec -it phoenix-unified-app mix ecto.migrate
```

**Rollback migration**:
```bash
docker exec -it phoenix-unified-app mix ecto.rollback
```

**Check migration status**:
```bash
docker exec -it phoenix-unified-app mix ecto.migrations
```

### Creating Release

For production deployment, create a release:

```bash
cd app

# Set environment
export MIX_ENV=prod

# Get dependencies
mix deps.get --only prod

# Compile
mix compile

# Build assets
mix assets.deploy

# Create release
MIX_ENV=prod mix release
```

The release will be in `_build/prod/rel/app_backend/`.

### Environment Variables

**Required for production**:
- `DATABASE_URL`: PostgreSQL connection string
- `SECRET_KEY_BASE`: Secret key for signing (generate with `mix phx.gen.secret`)
- `MQTT_HOST`: MQTT broker hostname
- `MQTT_PORT`: MQTT broker port

**Optional**:
- `PORT`: HTTP server port (default: 4000)
- `PHX_HOST`: Hostname for URL generation

---

## Troubleshooting

### Common Issues

#### Database Connection Errors

**Error**: `(Postgrex.Error) FATAL: password authentication failed`

**Solution**:
1. Check `DATABASE_URL` in environment or `config/dev.exs`
2. Verify PostgreSQL is running: `docker ps | grep postgres`
3. Reset database: `docker exec -it phoenix-unified-app mix ecto.reset`

#### MQTT Connection Errors

**Error**: `Failed to connect to MQTT broker`

**Solution**:
1. Verify MQTT broker is running: `docker ps | grep mqtt`
2. Check `MQTT_HOST` and `MQTT_PORT` environment variables
3. Test MQTT connection: `docker exec -it mqtt-broker mosquitto_pub -h localhost -t test -m "test"`

#### Migration Errors

**Error**: `Phoenix.Ecto.PendingMigrationError`

**Solution**:
```bash
docker exec -it phoenix-unified-app mix ecto.migrate
```

#### Port Already in Use

**Error**: `Port 4000 is already in use`

**Solution**:
1. Find process using port:
   ```bash
   # Linux/Mac
   lsof -i :4000
   
   # Windows
   netstat -ano | findstr :4000
   ```
2. Kill process or change port in `config/dev.exs`

#### Assets Not Loading

**Error**: CSS/JS files return 404

**Solution**:
```bash
# Rebuild assets
docker exec -it phoenix-unified-app mix assets.build

# Or restart container
docker compose restart phoenix-app
```

### Debugging

#### View Application Logs

```bash
# All services
docker compose logs -f

# Phoenix app only
docker logs -f phoenix-unified-app

# Last 100 lines
docker logs --tail 100 phoenix-unified-app
```

#### Interactive Elixir Shell

```bash
# Connect to running container
docker exec -it phoenix-unified-app iex -S mix

# Or start new session
docker exec -it phoenix-unified-app /app/bin/app_backend remote
```

#### Database Console

```bash
# PostgreSQL console
docker exec -it 2025fall-team13-mann-hummel-postgres-1 psql -U postgres -d my_app_dev

# Run queries
SELECT * FROM simulations;
```

#### MQTT Testing

```bash
# Subscribe to topic
docker exec -it mqtt-broker mosquitto_sub -h localhost -t "iot/status/#" -v

# Publish test message
docker exec -it mqtt-broker mosquitto_pub -h localhost -t "iot/test" -m "test message"
```

### Performance Issues

#### High CPU Usage

1. Check system metrics in Performance Dashboard
2. Review device count (too many devices can cause high CPU)
3. Check for infinite loops in GenServer message handlers

#### Memory Leaks

1. Monitor memory in Performance Dashboard
2. Check for processes accumulating state
3. Review ETS table sizes

#### Slow Database Queries

1. Add database indexes:
   ```elixir
   create index(:simulations, [:user_id])
   create index(:simulations, [:created_at])
   ```

2. Use `Ecto.Query` to optimize queries:
   ```elixir
   from(s in Simulation, where: s.user_id == ^user_id)
   |> Repo.all()
   ```

---

## Additional Resources

### Documentation

- **Phoenix Framework**: https://hexdocs.pm/phoenix/
- **Phoenix LiveView**: https://hexdocs.pm/phoenix_live_view/
- **Ecto**: https://hexdocs.pm/ecto/
- **Elixir**: https://elixir-lang.org/getting-started/

### Project-Specific Documentation

- **README.md**: Project overview and quick start
- **AGENTS.md**: Coding guidelines and conventions
- **TEST_GUIDE.md**: Testing guidelines and examples

### Getting Help

1. Check application logs: `docker compose logs -f`
2. Review error messages in browser console (F12)
3. Check Phoenix LiveView connection status
4. Verify all Docker containers are running: `docker ps`

---

## Version Information

- **Elixir**: 1.15+
- **Phoenix**: 1.8.1
- **Phoenix LiveView**: 1.1.0
- **Ecto**: 3.13
- **PostgreSQL**: 14+
- **MQTT Broker**: Eclipse Mosquitto (latest)

---

*Last Updated: 2025*


