{ self, identity, ... }:
{
  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 6;
  system.configurationRevision = self.rev or self.dirtyRev or null;
  system.primaryUser = identity.username;

  users.users.${identity.username}.home = "/Users/${identity.username}";

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit identity; };
    users.${identity.username} = ../home;
  };
}
