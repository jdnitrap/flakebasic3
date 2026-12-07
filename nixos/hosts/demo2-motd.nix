# Hostname service 1 for demo2: identifiable MOTD / banner.
{ ... }:
{
  environment.etc."motd".text = ''
    === flakebasic3 / demo2 ===
    One-repo fleet demo (Plasma). Users: admin1, user1, user2.
  '';
}
