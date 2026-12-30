{
  config,
  lib,
  srvos,
  ...
}:
{
  imports = [
    # system configuration (specific)
    ./hardware-configuration.nix
    ./system/networking.nix
    # system configuration (general)
    ../../modules/system/nixos-settings.nix
    ../../modules/system/user-quitlox.nix
    ../../modules/service-openssh.nix
    ../../modules/service-fail2ban.nix
    ../../modules/service-tailscale.nix
    ../../modules/extra-arion.nix
    ../../modules/extra-sops.nix
    ../../modules/bundle-cli.nix
    ../../modules/bundle-chezmoi.nix
    ../../modules/bundle-neovim.nix
    # application configuration
    ../../modules/service-traefik.nix
    ./modules/service-ddns-updater.nix
    ./modules/service-media.nix
    ./modules/application-yamtrack.nix
    ./modules/user-code.nix
    ./modules/application-opencode.nix
    ./modules/application-claude.nix
    ./modules/application-code-server.nix
    ./modules/service-beszel.nix
    ./modules/service-cup.nix
    ./modules/application-glance.nix
    ./modules/application-glance-extension-opencode.nix
    ./modules/application-homeassistant.nix
    ./modules/application-homeassistant-command-rebuild.nix
    ./modules/application-homeassistant-command-reboot.nix
    # server defaults (nice-to-haves) from srvos
    (srvos.outPath + "/nixos/common/detect-hostname-change.nix")
    (srvos.outPath + "/nixos/common/update-diff.nix")
  ];

  quitlox.traefik.domain = "home.quitlox.dev";
  quitlox.traefik.lan.subnet = "192.168.1.0/24";

  # ----- System -----
  # Use the systemd-boot EFI boot loader
  boot.loader.systemd-boot.enable = true;
  # Each kernel + initrd takes ~57 MB and /boot is only 487 MB.
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = true;

  # Performance (/tmp in RAM)
  boot.tmp.useTmpfs = true;
  # Limit tmpfs at 25% of RAM (default is 50%).
  boot.tmp.tmpfsSize = "25%";

  # Recover from hard lockup using hardware watchdog
  systemd.settings.Manager = {
    RuntimeWatchdogSec = "30s";
    RebootWatchdogSec = "10m";
  };

  system.stateVersion = "25.05";
  networking.hostName = "quitlox-homelab";
  time.timeZone = "Europe/Amsterdam";

  nixpkgs.config.permittedInsecurePackages = ["docker-28.5.2"]; # FIXME: Remove once updated to NixOS 26

  # ----- ZFS -----
  networking.hostId = "66f55652"; # head -c 8 /etc/machine-id
  boot.supportedFilesystems = [ "zfs" ];
  boot.zfs.forceImportRoot = false;
  boot.zfs.extraPools = [ "tank" ];
  services.zfs.autoScrub.enable = true;

  # Cap the Adaptive Adaptive Replacement Cache (ARC) at 4 GiB (25%).
  # Default is (System memory - 1GB = 15GB) which is to aggressive for a system
  # not solely running as a NAS.
  #
  # See: 
  # - https://wiki.nixos.org/wiki/ZFS#Changing_the_Adaptive_Replacement_Cache_size
  # - https://blog.thalheim.io/2025/10/17/zfs-ate-my-ram-understanding-the-arc-cache/
  # - https://openzfs.github.io/openzfs-docs/Performance%20and%20Tuning/Workload%20Tuning.html#adaptive-replacement-cache
  #
  # Value is in bytes; 4 * 1024^3 = 4294967296.
  #
  # Block cloning is disabled: a cross-dataset "copy" of a large file becomes a
  # clone, and committing the clone table on spinning disks stalled the pool
  # for hours (data loss on 25 and 27 Dec 2026). Imports must be hardlinks.
  boot.kernelParams = [
    "zfs.zfs_arc_max=4294967296"
    "zfs.zfs_bclone_enabled=0"
    # Temporary: cap blocks freed per transaction while the old datasets'
    # cloned blocks are released. Remove once `zpool get freeing tank` is 0.
    "zfs.zfs_async_block_max_blocks=2000"
  ];

  # `sudo zpool create -o ashift=12 -O xattr=sa -O compression=lz4 -O atime=off -O mountpoint=none tank mirror "$D1" "$D2"`
  # `sudo zfs set canmount=off tank`
  # `sudo zfs create -o mountpoint=/srv/media -o recordsize=1M tank/media`
  #
  # One dataset on purpose: movies/, tvshows/, anime/ and torrents/ are plain
  # directories (created by tmpfiles in service-media.nix), because hardlinks
  # cannot cross dataset boundaries.

  # ----- SSL -----
  # Automated SSL certificate process for Hetzner managed domains.
  sops.secrets."hetzner/cloud-apikey" = { owner = "traefik"; group = "traefik"; };
  environment.etc."traefik/hetzner.env".text = "HETZNER_API_TOKEN_FILE=${config.sops.secrets."hetzner/cloud-apikey".path}\n";
  services.traefik = {
    environmentFiles = [ "/etc/traefik/hetzner.env" ];
    staticConfigOptions = {
      certificatesResolvers.letsencrypt.acme = {
        email = "kevin.witlox@upcmail.nl";
        storage = "${config.services.traefik.dataDir}/acme.json";
        dnsChallenge.provider = "hetzner";
        # We explicitly set public resolvers, as dnsmasq is set up to resolve
        # our domain internally
        # Cloudflare 1.1.1.1 Google 8.8.8.8
        dnsChallenge.resolvers = [ "1.1.1.1:53" "8.8.8.8:53" ];
        dnsChallenge.propagation.disableChecks = true;      # replaces disablePropagationCheck
        dnsChallenge.propagation.delayBeforeChecks = "10s"; # optional, give TXT time to appear
      };
    };
  };
}
