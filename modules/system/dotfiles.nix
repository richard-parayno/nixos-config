{ ... }:
{
  # Links every file under dotfiles/ into ~/.config at the same relative path,
  # pointing at the live checkout (~/nixos-config) rather than the Nix store.
  # Editing a dotfile takes effect without a rebuild; adding or removing one
  # needs a rebuild (and a re-login, or `systemd-tmpfiles --user --create`).
  flake.nixosModules.dotfiles =
    { lib, ... }:
    let
      dir = ../../dotfiles;
      relative = file: lib.removePrefix "${toString dir}/" (toString file);
    in
    {
      # L+ replaces whatever is at the target, so an app that swapped the link
      # for a real file can't block activation the way home-manager could
      systemd.user.tmpfiles.rules = map (
        file:
        let
          path = relative file;
        in
        "L+ %h/.config/${path} - - - - %h/nixos-config/dotfiles/${path}"
      ) (lib.filesystem.listFilesRecursive dir);
    };
}
