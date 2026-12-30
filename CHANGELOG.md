# Changelog

## 0.1.0

The first version in a repository of its own. It goes with bacnet.blood 0.7.0 and serial.blood 0.2.0, and is the package `bacnet_mstp`
of the folder `mstp/` of bacnet.blood 0.7.0, unchanged but for where it takes `bacnet` from. Pre-alpha, never tried with a
real controller.

- `Mstp`: the network layer of the `bacnet` client over an RS-485 trunk, as a master station, at 9600 to 115200 baud.
- `Port.serial` opens and sets the port; `Port.descriptor` takes one that is open.
- `Monitor` tells whether the station is in the ring, and why not.
- `Frame`, `Receiver` and `Master`: the frames and the master node as code without a port or a clock.

If you used the folder `mstp/` of a clone of bacnet.blood: the names are the same, only the `Dep` in `package.blood` changes.
