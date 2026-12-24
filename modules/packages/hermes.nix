{ inputs, ... }:
{
  # Hermes Agent CLI only; configuration stays imperative in ~/.hermes
  # (`hermes setup`, `hermes gateway install` for the systemd user service).
  flake.modules.homeManager.hermes =
    { pkgs, ... }:
    {
      home.packages = [
        inputs.hermes-agent.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
}
