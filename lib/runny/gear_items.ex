defmodule Runny.GearItems do
  @moduledoc """
  The GearItems context.
  """

  import Ecto.Query, warn: false
  alias Runny.Repo

  alias Runny.GearItems.GearItem
  alias Runny.Accounts.Scope

  @doc """
  Subscribes to scoped notifications about any gear_item changes.

  The broadcasted messages match the pattern:

    * {:created, %GearItem{}}
    * {:updated, %GearItem{}}
    * {:deleted, %GearItem{}}

  """
  def subscribe_gear_items(%Scope{} = scope) do
    key = scope.user.id

    Phoenix.PubSub.subscribe(Runny.PubSub, "user:#{key}:gear_items")
  end

  defp broadcast_gear_item(%Scope{} = scope, message) do
    key = scope.user.id

    Phoenix.PubSub.broadcast(Runny.PubSub, "user:#{key}:gear_items", message)
  end

  @doc """
  Returns the list of gear_items.

  ## Examples

      iex> list_gear_items(scope)
      [%GearItem{}, ...]

  """
  def list_gear_items(%Scope{} = scope) do
    Repo.all_by(GearItem, user_id: scope.user.id)
  end

  @doc """
  Gets a single gear_item.

  Raises `Ecto.NoResultsError` if the Gear item does not exist.

  ## Examples

      iex> get_gear_item!(scope, 123)
      %GearItem{}

      iex> get_gear_item!(scope, 456)
      ** (Ecto.NoResultsError)

  """
  def get_gear_item!(%Scope{} = scope, id) do
    Repo.get_by!(GearItem, id: id, user_id: scope.user.id)
  end

  @doc """
  Creates a gear_item.

  ## Examples

      iex> create_gear_item(scope, %{field: value})
      {:ok, %GearItem{}}

      iex> create_gear_item(scope, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_gear_item(%Scope{} = scope, attrs) do
    with {:ok, gear_item = %GearItem{}} <-
           %GearItem{}
           |> GearItem.changeset(attrs, scope)
           |> Repo.insert() do
      broadcast_gear_item(scope, {:created, gear_item})
      {:ok, gear_item}
    end
  end

  @doc """
  Updates a gear_item.

  ## Examples

      iex> update_gear_item(scope, gear_item, %{field: new_value})
      {:ok, %GearItem{}}

      iex> update_gear_item(scope, gear_item, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_gear_item(%Scope{} = scope, %GearItem{} = gear_item, attrs) do
    true = gear_item.user_id == scope.user.id

    with {:ok, gear_item = %GearItem{}} <-
           gear_item
           |> GearItem.changeset(attrs, scope)
           |> Repo.update() do
      broadcast_gear_item(scope, {:updated, gear_item})
      {:ok, gear_item}
    end
  end

  @doc """
  Deletes a gear_item.

  ## Examples

      iex> delete_gear_item(scope, gear_item)
      {:ok, %GearItem{}}

      iex> delete_gear_item(scope, gear_item)
      {:error, %Ecto.Changeset{}}

  """
  def delete_gear_item(%Scope{} = scope, %GearItem{} = gear_item) do
    true = gear_item.user_id == scope.user.id

    with {:ok, gear_item = %GearItem{}} <-
           Repo.delete(gear_item) do
      broadcast_gear_item(scope, {:deleted, gear_item})
      {:ok, gear_item}
    end
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking gear_item changes.

  ## Examples

      iex> change_gear_item(scope, gear_item)
      %Ecto.Changeset{data: %GearItem{}}

  """
  def change_gear_item(%Scope{} = scope, %GearItem{} = gear_item, attrs \\ %{}) do
    true = gear_item.user_id == scope.user.id

    GearItem.changeset(gear_item, attrs, scope)
  end
end
