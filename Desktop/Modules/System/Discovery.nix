# Network discovery: mDNS (Avahi) and WS-Discovery (Samba).
{ ... }:

{
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    nssmdns6 = true;
    openFirewall = true;
    publish = {
      enable = true;
      addresses = true;
      workstation = true;
      userServices = true;
      domain = true;
    };
  };

  # Makes the Samba server visible in the Network folder of Windows.
  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };
}
