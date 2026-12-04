# Hostname service 1 for demo1: identifiable MOTD / banner.
{ ... }:
{
  environment.etc."motd".text = ''
    === flakebasic3 / demo1 ===
    One-repo fleet demo (GNOME). Users: admin1, user1, user2.
  '';
}
