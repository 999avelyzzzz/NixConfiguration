# ODDOR handbrake (1021:1888) USB -> uinput bridge.
#
# The kernel usbhid driver does not bind to this device, but libusb can read it.
# One Python script reads the raw interrupt endpoint and writes a virtual
# joystick, so Wine, Proton and Assetto Corsa see a normal joystick.
#
# Everything lives in this one file. A systemd unit is still needed: the bridge
# must run forever, and udev kills the processes that it starts.
{ pkgs, ... }:

let
  pythonEnv = pkgs.python3.withPackages (ps: [ ps.pyusb ps.evdev ]);

  bridge = pkgs.writeScriptBin "oddor-handbrake-bridge" ''
    #!${pythonEnv}/bin/python3
    """Bridge the ODDOR handbrake (1021:1888) to a virtual uinput joystick.

    Input report (5 bytes):
      byte 0     : bits 0-2 = three buttons, bits 3-7 = padding
      bytes 1-2  : axis 1, uint16 little endian, range 0-32767
      bytes 3-4  : axis 2, uint16 little endian, range 0-32767

    The loop never exits. When the device is missing or disconnects, it waits
    2 seconds and tries again.
    """

    import struct
    import time

    import usb.core
    import usb.util
    from evdev import UInput, ecodes, AbsInfo

    VENDOR_ID = 0x1021
    PRODUCT_ID = 0x1888
    EP_IN = 0x81
    READ_SIZE = 64
    RETRY_DELAY = 2


    def log(msg):
        print(msg, flush=True)


    def find_device():
        return usb.core.find(idVendor=VENDOR_ID, idProduct=PRODUCT_ID)


    def run_once():
        dev = find_device()
        if dev is None:
            return False

        try:
            if dev.is_kernel_driver_active(0):
                dev.detach_kernel_driver(0)
        except (NotImplementedError, usb.core.USBError):
            pass

        dev.set_configuration()
        usb.util.claim_interface(dev, 0)

        capabilities = {
            ecodes.EV_KEY: [ecodes.BTN_TRIGGER, ecodes.BTN_THUMB, ecodes.BTN_THUMB2],
            ecodes.EV_ABS: [
                (ecodes.ABS_X, AbsInfo(value=0, min=0, max=32767, fuzz=0, flat=0, resolution=0)),
                (ecodes.ABS_Y, AbsInfo(value=0, min=0, max=32767, fuzz=0, flat=0, resolution=0)),
            ],
        }

        ui = UInput(capabilities, name="ODDOR Handbrake (bridge)", vendor=VENDOR_ID, product=PRODUCT_ID)
        log("[handbrake-bridge] device found, virtual joystick created: " + ui.device.path)

        buttons = [ecodes.BTN_TRIGGER, ecodes.BTN_THUMB, ecodes.BTN_THUMB2]
        last_btn_state = [0, 0, 0]

        try:
            while True:
                try:
                    data = dev.read(EP_IN, READ_SIZE, timeout=2000)
                except usb.core.USBError as e:
                    if e.errno == 110:
                        # Timeout: normal when the device sends nothing new.
                        continue
                    log("[handbrake-bridge] device gone or USB error (" + str(e) + "), retry in " + str(RETRY_DELAY) + "s")
                    return True

                if len(data) < 5:
                    continue

                btn_byte, axis1, axis2 = struct.unpack_from("<BHH", bytes(data), 0)

                for i in range(3):
                    state = (btn_byte >> i) & 1
                    if state != last_btn_state[i]:
                        ui.write(ecodes.EV_KEY, buttons[i], state)
                        last_btn_state[i] = state

                ui.write(ecodes.EV_ABS, ecodes.ABS_X, axis1)
                ui.write(ecodes.EV_ABS, ecodes.ABS_Y, axis2)
                ui.syn()
        finally:
            try:
                usb.util.release_interface(dev, 0)
            except usb.core.USBError:
                pass
            ui.close()


    def main():
        log("[handbrake-bridge] started, waiting for device 1021:1888...")
        while True:
            try:
                found = run_once()
                if not found:
                    time.sleep(RETRY_DELAY)
            except Exception as e:
                log("[handbrake-bridge] unexpected error: " + str(e))
                time.sleep(RETRY_DELAY)


    if __name__ == "__main__":
        main()
  '';
in
{
  hardware.uinput.enable = true;

  # Force the hiddev node for this device, so libusb can take it.
  boot.kernelParams = [ "usbhid.quirks=0x1021:0x1888:0x8" ];

  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ATTR{idVendor}=="1021", ATTR{idProduct}=="1888", MODE="0660", TAG+="uaccess"
  '';

  systemd.services.oddor-handbrake = {
    description = "ODDOR Handbrake USB to uinput bridge (1021:1888)";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-udev-settle.service" ];
    serviceConfig = {
      ExecStart = "${bridge}/bin/oddor-handbrake-bridge";
      Restart = "always";
      RestartSec = 2;
      Nice = -5;
    };
  };
}
