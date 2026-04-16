{ config, lib, ... }:
{
  options.lb.backendIp = lib.mkOption {
    type = lib.types.str;
    description = "Private IP of the web backend";
  };

  config = {
    services.nginx = {
      enable = true;
      recommendedProxySettings = true;
      virtualHosts.default = {
        default = true;
        locations."/" = {
          proxyPass = "http://${config.lb.backendIp}";
        };
      };
    };

    networking.firewall.allowedTCPPorts = [ 80 443 ];

    users.users.root.openssh.authorizedKeys.keys = [
      # Replace with your public SSH key
      "ssh-rsa CHANGEME"
    ];

    system.stateVersion = "24.11";
  };
}
