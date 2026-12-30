# bacnet-mstp.blood

BACnet MS/TP (BACnet over an RS-485 trunk) for [Blood](https://github.com/anomalyco/blood), on Linux and in Blood alone: no `stty`,
no C code. The package `bacnet_mstp` makes a program a master station of the trunk, and gives the client of
[bacnet.blood](https://github.com/Wobi848/bacnet.blood) a network layer over it: search, read and write are called as over IP.

> **Pre-alpha. Do not try it on a plant.** It has only been run against simulators and other programs, over pseudo-terminals
> and a short line between two USB adapters, never with a real controller. A station that gets the timing wrong disturbs every
> station of the trunk. It was also written without the text of the standard at hand.

## Add it to a program

Built with Blood 0.0.26; no other version was tried. In `package.blood`:

```text
Package {
    name: "app"
    entry: "app.main"
    caps: [.Fs, .Net, .Clock, .Scheduler, .Stdio]
    ffi: Ffi {}
    deps: [
        Dep { name: "bacnet", source: .Git { url: "https://github.com/Wobi848/bacnet.blood.git", tag: "v0.7.0" }, caps: [.Net, .Clock] },
        Dep { name: "bacnet_mstp", source: .Git { url: "https://github.com/Wobi848/bacnet-mstp.blood.git", tag: "v0.1.0" }, caps: [.Fs, .Net, .Clock, .Scheduler], allow_ffi: true },
        Dep { name: "serial", source: .Git { url: "https://github.com/Wobi848/serial.blood.git", tag: "v0.2.0" }, caps: [.Fs], allow_ffi: true },
    ]
}
```

Then `blood pkg lock`. [serial.blood](https://github.com/Wobi848/serial.blood) opens the port. It makes system calls, which is why
`ffi` has to be allowed.

**The three versions belong together.** A program has one version of `bacnet`: with another tag than the one above,
Blood refuses with "incompatible versions". The [changelog](CHANGELOG.md) says which go with which.

## Read the names on a trunk

`names_on_the_trunk` is called inside `provide { serial.System }`; the whole program is
[examples/trunk_names](examples/trunk_names/main.blood).

```rust
/// The names of the devices on the trunk, read as station `station` through the serial device `path`.
fn names_on_the_trunk(path: str, station: u8) -> Vec<str> needs { serial.System, std.sys.Threads, std.sys.Fs, std.sys.Net, std.sys.Poll, std.sys.Clock } fails { std.sys.IoError, bacnet.Error, bacnet_mstp.BadSettings } {
    let settings = bacnet_mstp.Settings { address: station, baud: 38400 }
    let port = bacnet_mstp.Port.serial(path, settings.baud)
    let monitor = bacnet_mstp.Monitor.new()
    defer monitor.release()
    let names: Vec<str> = []
    provide { bacnet_mstp.Mstp(move port, settings, bacnet_mstp.StationOptions {}, monitor) } {
        if monitor.wait_joined(10_000_000_000) == .Joined {
            let client = bacnet.Client.new()
            client.options.max_apdu = 480
            let everyone = bacnet_mstp.address_of(bacnet_mstp.BROADCAST)
            for device in bacnet.search(everyone, .Broadcast, 3_000_000_000)? {
                names.push(client.read_name(device, device.id)?)
            }
        }
    }
    names
}
```

- `address` is the program's own station, 0 to 127: one that nobody else on the trunk has.
- Wait for `.Joined` first. It can take 5 s and more, and what is sent before may be dropped.
- An adapter that gives back what it sends needs `StationOptions { echo: true }`.
- A write goes to one device and changes it, only when you call it.

Everything else (faults and how they are told, the end of the layer, USB adapters, what was tried and what not) is on the page
[MS/TP](https://github.com/Wobi848/bacnet.blood/blob/main/docs/mstp.md) of bacnet.blood.

## Where it is written

In the folder `mstp/` of [bacnet.blood](https://github.com/Wobi848/bacnet.blood), where it is also tested against other
implementations. A script copies it here for each version, because Blood 0.0.26 cannot fetch a package from a folder of another one's
repository. Please open issues and changes there; the `.blood` files at the top of this repository are overwritten.

MIT licence.
