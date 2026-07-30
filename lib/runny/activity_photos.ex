defmodule Runny.ActivityPhotos do
  @moduledoc """
  The ActivityPhotos context.
  """

  import Ecto.Query, warn: false
  alias Runny.Repo

  alias Runny.ActivityPhotos.ActivityPhoto

  @doc """
  Returns the list of activity_photos.

  ## Examples

      iex> list_activity_photos()
      [%ActivityPhoto{}, ...]

  """
  def list_activity_photos do
    Repo.all(ActivityPhoto)
  end

  @doc """
  Gets a single activity_photo.

  Raises `Ecto.NoResultsError` if the Activity photo does not exist.

  ## Examples

      iex> get_activity_photo!(123)
      %ActivityPhoto{}

      iex> get_activity_photo!(456)
      ** (Ecto.NoResultsError)

  """
  def get_activity_photo!(id), do: Repo.get!(ActivityPhoto, id)

  @doc """
  Creates a activity_photo.

  ## Examples

      iex> create_activity_photo(%{field: value})
      {:ok, %ActivityPhoto{}}

      iex> create_activity_photo(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_activity_photo(attrs) do
    %ActivityPhoto{}
    |> ActivityPhoto.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a activity_photo.

  ## Examples

      iex> update_activity_photo(activity_photo, %{field: new_value})
      {:ok, %ActivityPhoto{}}

      iex> update_activity_photo(activity_photo, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_activity_photo(%ActivityPhoto{} = activity_photo, attrs) do
    activity_photo
    |> ActivityPhoto.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a activity_photo.

  ## Examples

      iex> delete_activity_photo(activity_photo)
      {:ok, %ActivityPhoto{}}

      iex> delete_activity_photo(activity_photo)
      {:error, %Ecto.Changeset{}}

  """
  def delete_activity_photo(%ActivityPhoto{} = activity_photo) do
    Repo.delete(activity_photo)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking activity_photo changes.

  ## Examples

      iex> change_activity_photo(activity_photo)
      %Ecto.Changeset{data: %ActivityPhoto{}}

  """
  def change_activity_photo(%ActivityPhoto{} = activity_photo, attrs \\ %{}) do
    ActivityPhoto.changeset(activity_photo, attrs)
  end
end
