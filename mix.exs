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
      # HTTP server for web UI and REST API (for Render deployment)
      {:plug_cowboy, "~> 2.6", only: [:prod]},
      {:jason, "~> 1.4", only: [:prod]}
    ]
  end
end
