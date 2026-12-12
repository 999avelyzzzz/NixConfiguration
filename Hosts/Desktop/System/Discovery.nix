# Network discovery: mDNS (Avahi) and WS-Discovery (Samba).
{ ... }:

{
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    nssmdns6 = true;
    openFirewall = true;

    settings.publish = {
      "disable-publishing" = false;
      "disable-user-service-publishing" = false;
      "publish-addresses" = true;
      "publish-workstation" = true;
      "publish-domain" = true;
    };
  };

  # Makes the Samba server visible in the Network folder of Windows.
  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };
}
