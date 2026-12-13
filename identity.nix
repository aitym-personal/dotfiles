let
  username = "aitym";
  home = "/Users/${username}";
in
{
  inherit username home;
  fullName = "Aitym Ramazanov";
  email = "ramazanov.aitym@gmail.com";
  githubUser = "aitym-ramazanov";
  hostname = "macbook";
  personalDir = "${home}/.config/dotfiles";
}
