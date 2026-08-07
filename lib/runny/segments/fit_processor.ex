defmodule Runny.Segments.FitProcessor do
  alias Runny.Repo
  alias Runny.Segments.{LapSegment, Trackpoint, GeoUtils}

  def process_file(file_path, activity_id) when is_integer(activity_id) do
    case FitFile.from_file(file_path) do
      {:ok, records} ->
        trackpoints_list =
          records
          |> Stream.filter(&(&1.kind == "record"))
          |> Stream.map(fn record ->
            fields = extract_fields(record.fields)

            %{
              timestamp_str: Map.get(fields, "timestamp"),
              timestamp: parse_iso8601!(Map.get(fields, "timestamp")),
              heart_rate: parse_int(Map.get(fields, "heart_rate")),
              speed: parse_float(Map.get(fields, "enhanced_speed") || Map.get(fields, "speed")),
              distance_offset: parse_float(Map.get(fields, "distance")),
              geom:
                GeoUtils.to_wgs84(
                  Map.get(fields, "position_lat"),
                  Map.get(fields, "position_long")
                )
            }
          end)
          |> Enum.reject(&is_nil(&1.timestamp_str))

        if Enum.empty?(trackpoints_list) do
          {:error, :no_gps_points}
        else
          records
          |> Stream.filter(&(&1.kind == "lap"))
          |> Stream.with_index()
          |> Enum.each(fn {lap_record, index} ->
            fields = extract_fields(lap_record.fields)
            start_time_str = Map.get(fields, "start_time")
            end_time_str = Map.get(fields, "timestamp")

            {:ok, lap} =
              %LapSegment{}
              |> LapSegment.changeset(%{
                activity_id: activity_id,
                lap_index: index,
                total_distance: parse_float(Map.get(fields, "total_distance")),
                total_elapsed_time: parse_float(Map.get(fields, "total_elapsed_time")),
                avg_heart_rate: parse_int(Map.get(fields, "avg_heart_rate")),
                max_heart_rate: parse_int(Map.get(fields, "max_heart_rate")),
                avg_power: parse_int(Map.get(fields, "avg_power")),
                start_time: parse_iso8601!(start_time_str)
              })
              |> Repo.insert()

            db_payload =
              trackpoints_list
              |> Enum.filter(fn pt ->
                pt.timestamp_str >= start_time_str and pt.timestamp_str <= end_time_str
              end)
              |> Enum.map(fn pt ->
                %{
                  lap_segment_id: lap.id,
                  timestamp: pt.timestamp,
                  heart_rate: pt.heart_rate,
                  speed: pt.speed,
                  distance_offset: pt.distance_offset,

                  # FIX: Force Postgrex to handle the GeoJSON string structure natively
                  geom: pt.geom
                }
              end)

            unless Enum.empty?(db_payload) do
              # Since insert_all bypasses schema extensions, wrap the geometry mapping safely 
              # using database fragments if Postgrex throws type validation errors.
              # Alternatively, use structured iterative insertion if payload volume is stable.
              Enum.each(db_payload, fn point_data ->
                %Trackpoint{}
                |> Trackpoint.changeset(point_data)
                |> Repo.insert!()
              end)
            end
          end)

          {:ok, :success}
        end

      {:error, reason} ->
        {:error, {:parsing_failed, reason}}
    end
  end

  defp extract_fields(fields) do
    Map.new(fields, fn f -> {f.name, f.value} end)
  end

  defp parse_iso8601!(nil), do: nil

  defp parse_iso8601!(str) do
    {:ok, datetime, _} = DateTime.from_iso8601(str)
    datetime
  end

  defp parse_int(nil), do: nil
  defp parse_int(str), do: String.to_integer(to_string(str))

  defp parse_float(nil), do: nil

  defp parse_float(str) do
    case Float.parse(to_string(str)) do
      {float, _} -> float
      :error -> nil
    end
  end
end
