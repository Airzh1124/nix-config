{ lib, pkgs, ... }:

let
  # Boot menus only show on the internal panel; BootNext skips them once.
  # 0000 is "Windows Boot Manager" in `efibootmgr`.
  rebootWindows = pkgs.writeShellApplication {
    name = "reboot-windows";
    text = ''
      sudo ${lib.getExe' pkgs.efibootmgr "efibootmgr"} --bootnext 0000
      systemctl reboot
    '';
  };
in
{
  hm.home.packages = [ rebootWindows ];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.loader = {
    efi.canTouchEfiVariables = true;
    systemd-boot = {
      enable = true;
      # The ESP is 1 GiB (~1022 MB usable), of which ~38 MB is the firmware
      # image G615LR.bin. Generations share identical initrds and kernels, but
      # each distinct one costs ~43 MB (initrd) or ~14 MB (kernel), and the
      # installer copies new files before deleting old ones. Fifteen
      # generations fit even when every one has its own kernel and initrd; a
      # full ESP aborts the install, so lower this if /boot gets close to full.
      # Older system generations remain in the Nix profile until nh-clean.
      configurationLimit = 15;
      # The boot menu editor allows passing init=/bin/sh without a password.
      editor = false;
    };
  };
}
