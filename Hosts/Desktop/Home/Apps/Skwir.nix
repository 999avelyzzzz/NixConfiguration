# Skwir: file manager (Rust, GPUI). Opens folders for every program and is
# the file chooser through the XDG desktop portal.
{ ... }:

{
  programs.skwir = {
    enable = true;

    # skwir is the default handler for folders (inode/directory).
    defaultFileManager = true;

    # skwir provides the Open and Save dialogs for Niri.
    fileChooser = {
      enable = true;
      desktops = [ "niri" ];
    };
  };
}
