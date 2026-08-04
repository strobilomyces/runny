defmodule Runny.DataCase do
  @moduledoc """
  This module defines the setup for tests requiring
  access to the application's data layer.
  """

  use ExUnit.CaseTemplate

  using do
    quote do
      alias Runny.Repo

      import Ecto
      import Ecto.Changeset
      import Ecto.Query
      import Runny.DataCase
    end
  end

  setup tags do
    # 1. Handle standard Ecto sandbox isolation
    Runny.DataCase.setup_sandbox(tags)
    
    # 2. Automatically copy the test file and register the clean up callback
    Runny.DataCase.setup_test_uploads()

    :ok
  end

  @doc """
  Sets up the sandbox based on the test tags.
  """
  def setup_sandbox(tags) do
    pid = Ecto.Adapters.SQL.Sandbox.start_owner!(Runny.Repo, shared: not tags[:async])
    on_exit(fn -> Ecto.Adapters.SQL.Sandbox.stop_owner(pid) end)
  end

  @doc """
  Ensures upload directory exists, copies test file, and cleans up on exit.
  """
  def setup_test_uploads do
    # Moves up one level to look inside fixtures/
    source_path = Path.expand("../support/fixtures/run.fit", __DIR__)
    
    dest_dir = Path.expand("../../priv/static/uploads", __DIR__)
    dest_path = Path.join(dest_dir, "run.fit")

    File.mkdir_p!(dest_dir)
    
    case File.read(source_path) do
      {:ok, binary} ->
        # Overwrite safely if it exists, creating it if it doesn't
        File.write!(dest_path, binary, [:write])
        
      {:error, reason} ->
        raise "Cannot find FIT file at: #{source_path}. Reason: #{inspect(reason)}"
    end

    on_exit(fn ->
      File.rm(dest_path)
    end)
  end

  @doc """
  A helper that transforms changeset errors into a map of messages.
  """
  def errors_on(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {message, opts} ->
      Regex.replace(~r"%{(\w+)}", message, fn _, key ->
        opts |> Keyword.get(String.to_existing_atom(key), key) |> to_string()
      end)
    end)
  end
end
