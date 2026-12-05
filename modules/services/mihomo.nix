{
  config,
  lib,
  paths,
  pkgs,
  ...
}:

{
  services.mihomo = {
    enable = true;
    package = pkgs.mihomo;

    # TUN mode needs system-level capabilities; proxy rules and secrets stay outside the flake.
    tunMode = true;
    configFile = paths.user.mihomoConfigFile;
  };

  # Auto-redirect DNATs container traffic to mihomo; default bridge only, compose br-* not covered.
  networking.firewall.extraCommands = lib.mkIf config.virtualisation.docker.enable ''
    iptables -w -A nixos-fw -i docker0 -s 172.17.0.0/16 \
      -p tcp -m conntrack --ctstate DNAT -j nixos-fw-accept
  '';
}
