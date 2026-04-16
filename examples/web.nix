{ ... }:
{
  services.nginx = {
    enable = true;
    virtualHosts.default = {
      default = true;
      locations."/" = {
        return = ''200 "hello world\n"'';
        extraConfig = "default_type text/plain;";
      };
    };
  };

  networking.firewall.allowedTCPPorts = [ 80 ];

  users.users.root.openssh.authorizedKeys.keys = [
    # Replace with your public SSH key
    "ssh-rsa CHANGEME"
  ];

  system.stateVersion = "24.11";
}
