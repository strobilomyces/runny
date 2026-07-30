defmodule Runny.TimeHelpers do
  def display_duration(%DateTime{} = later, %DateTime{} = earlier) do
    total_seconds = DateTime.diff(later, earlier)

    hours = div(total_seconds, 3600)
    remainder = rem(total_seconds, 3600)
    minutes = div(remainder, 60)
    seconds = rem(remainder, 60)

    "#{hours}h #{minutes}m #{seconds}s"
  end
end
