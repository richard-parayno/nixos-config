{ self, inputs, ... }:
{
  flake.nixosModules.ssh =
    { pkgs, ... }:
    {
      services.openssh.enable = true;
      services.openssh.extraConfig = ''
        ClientAliveInterval 60
        ClientAliveCountMax 120
      '';

      programs.mosh.enable = true;
      programs.mosh.openFirewall = true;

      programs.gnupg.agent = {
        enable = true;
        pinentryPackage = pkgs.pinentry-qt;
        enableSSHSupport = false; # keys are unencrypted, ssh reads them directly
      };

      programs.ssh.startAgent = true;

      # missing files are skipped, so this is safe on every host
      programs.ssh.extraConfig = ''
        Host *
          AddKeysToAgent yes
          IdentityFile ~/.ssh/richard-nixos-ed25519
          IdentityFile ~/.ssh/id_ed25519
      '';
    };
}
