defmodule ChatPersistTest do
  use ExUnit.Case
  doctest ChatPersist

  test "greets the world" do
    assert ChatPersist.hello() == :world
  end
end
