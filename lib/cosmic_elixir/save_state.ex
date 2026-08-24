defmodule CosmicElixir.SaveState do
  @moduledoc """
  Manages persistent game state by reading/writing to a local JSON file.
  """

  @save_file "save_game.json"

  # Reads the save file. If it doesn't exist (or is corrupted), it creates a default one.
  def read_save do
    case File.read(@save_file) do
      {:ok, contents} ->
        case Jason.decode(contents, keys: :atoms) do
          {:ok, data} -> data
          {:error, _} -> reset_save() # If the JSON is manually broken, reset it
        end

      {:error, :enoent} ->
        reset_save() # If file doesn't exist, create it
    end
  end

  # Writes a map to the JSON file
  def write_save(state) do
    json = Jason.encode!(state, pretty: true)
    File.write!(@save_file, json)
  end

  # Helper to unlock a level and save to disk
  def unlock_level(level_id) do
    state = read_save()
    new_unlocked = Enum.uniq([level_id | state.unlocked_levels])
    write_save(%{state | unlocked_levels: new_unlocked})
  end

  # Creates a fresh save file with only Level 1 unlocked
  defp reset_save do
    default_state = %{unlocked_levels: [1]}
    write_save(default_state)
    default_state
  end
end
