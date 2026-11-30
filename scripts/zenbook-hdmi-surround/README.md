# zenbook-hdmi-surround

5.1 over HDMI to the Pioneer HTP-072/073 home theatre amplifier, on the ASUS
ZenBook UX482EGR only.

Two pieces, both needed:

- `sof-ipc4.conf`, to `/etc/modprobe.d/`. The audio of this laptop goes
  through the Sound Open Firmware DSP, and under the default IPC3 protocol its
  topology (`sof-hda-generic-2ch.tplg`) gives the HDMI outputs two channels and
  nothing more. Under IPC4 the same outputs take two to eight channels, checked
  with `aplay --dump-hw-params`. The internal microphones keep working, which
  is why this was chosen over the legacy HDA driver: that one gives multichannel
  and AC-3/DTS passthrough too, but drops the digital microphones, which only
  the DSP reads.
- `51-pioneer-surround.conf`, to `~/.config/wireplumber/wireplumber.conf.d/`.
  The UCM profile declares no channel count for HDMI and WirePlumber falls
  back to stereo, so this asks for six on the output whose ELD names the
  amplifier. The match is on that name, not on the port: it follows the
  amplifier to whichever HDMI pipe it lands on and leaves the monitors stereo.

Neither is a stow package because both are specific to this machine and this
amplifier: `configure_hdmi_surround` in `setup-machine.sh` installs them only
when the DMI product name is the UX482EGR. The modprobe option needs a reboot.

The amplifier only sees the TV through its own HDMI output, shared with the
Raspberry Pi media centre, and the chain carries 1080p at 30 Hz at most: that
mode is pinned in the per-machine `outputs.local.kdl`, which is not in the repo.

To check after a reboot: `cat /sys/module/snd_sof_pci/parameters/ipc_type`
should print 1, `pactl list short sinks` should show the amplifier's sink at
6ch, and `speaker-test -D pipewire -c 6 -t wav -l 1` names each speaker.
