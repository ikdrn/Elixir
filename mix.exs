defmodule ElixirChat.MixProject do
  use Mix.Project

  def project do
    [
      app: :elixir_chat,
      version: "0.1.0",
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger],
      mod: {ElixirChat.Application, []}
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      # Pure Elixir implementation - no external dependencies required
      # This showcases Elixir's core features without external deps
    ]
  end
end
