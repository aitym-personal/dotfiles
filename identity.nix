let
  username = "aitym";
  home = "/Users/${username}";
in
{
  inherit username home;
  fullName = "Aitym Ramazanov";
  email = "ramazanov.aitym@gmail.com";
  hostname = "macbook";
  personalDir = "${home}/.config/dotfiles";
}
