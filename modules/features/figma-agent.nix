{ ... }:
{
  flake.nixosModules.figma-agent =
    { pkgs, ... }:
    {
      # config lives in dotfiles/figma-agent/config.json (see the dotfiles module)
      environment.systemPackages = [ pkgs.figma-agent ];

      systemd.user.services.figma-agent = {
        description = "Figma Agent for Linux - Local Font Access";
        documentation = [ "https://github.com/neetly/figma-agent-linux" ];
        after = [ "network.target" ];
        wantedBy = [ "default.target" ];
        serviceConfig = {
          ExecStart = "${pkgs.figma-agent}/bin/figma-agent";
          Restart = "on-failure";
          RestartSec = "5s";
          # Security hardening
          PrivateTmp = true;
          NoNewPrivileges = true;
          ProtectSystem = "strict";
          ProtectHome = "read-only";
        };
      };

      systemd.user.sockets.figma-agent = {
        description = "Figma Agent Socket";
        documentation = [ "https://github.com/neetly/figma-agent-linux" ];
        listenStreams = [ "127.0.0.1:44950" ];
        socketConfig.Accept = false;
        wantedBy = [ "sockets.target" ];
      };
    };
}
