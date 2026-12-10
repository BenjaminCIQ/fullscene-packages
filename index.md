# Setting up a Fullscene home box

The home box lets the phones in your household use your home cameras in Fullscene calls. It keeps the
cameras' passwords, gives a camera's picture only to a phone of your household that has booked it, and
talks only to your home network.

## What you need

- A Raspberry Pi 4 or 5 with 64-bit **Raspberry Pi OS** (the version built on Debian 13, "trixie"), or
  64-bit **Debian 13**. Nothing else is supported. The box may run other software too.
- A network cable from the Pi to your router. On Wi-Fi, calls see about twice as many short stalls.
- Your cameras on the same home network. If your router lets you, give each camera a fixed address
  (often called "address reservation" or "static DHCP").
- A way to type commands on the Pi: a keyboard and screen, or SSH.

## Install

Type, or paste, this one line on the Pi:

```sh
curl -fsSLo fullscene-install.sh https://benjaminciq.github.io/fullscene-packages/install.sh && echo "1e9c73f65b2ab2b33c9241051da3c7b72465e2f4ebf81ede82336cf8bde99847  fullscene-install.sh" | sha256sum -c && sudo sh fullscene-install.sh
```

It downloads the install script and runs it only if the file is exactly the one this line was made for.
The script adds the Fullscene package source, with its key and limits, and installs the `fullscene-box`
package. Refreshing the Pi's package lists can take several minutes on a Pi; let it run. At the end the Pi
shows a QR code.

In the Fullscene app, choose **Set up a home box**, then scan the code, or paste the text shown under it.
The code works for 15 minutes. For a new code: `sudo fullscene-box claim`.

## If the Pi runs a firewall

The box adds its own firewall rules but cannot open ports that another firewall on the Pi closes. If you
use one that blocks by default (for example ufw), let these in **from your home network only**:

| What | Protocol and port |
|---|---|
| The phones | TCP 8321 |
| Camera pictures for the phones | TCP 8322 |
| Answers to the camera search | UDP from port 3702 to port 8323 |

## Updates

Updates install by themselves at night. A new version never interrupts a call: the box switches to it
once no camera is in use. If a camera stays in use for a whole week, the box switches at night anyway.
Each switch locks the box until a phone of yours connects; the app does that by itself.

The package source the update downloads from may supply only the `fullscene-box` package: your system's
other updates are not touched. Packages are signed with the key whose fingerprint is
`CFE212C5A4F2A2AFE56BF098A00C49CBDFD86D84`.

## Commands

| Command | What it does |
|---|---|
| `sudo fullscene-box claim` | A new code to pair your first phone |
| `sudo fullscene-box claim --force` | Removes every paired phone, then shows a new code |
| `sudo fullscene-box reset` | A new identity for the box; every phone must pair again |
| `fullscene-box status` | Whether everything is running, whether an update waits, the next nightly update, and the address phones use |
| `sudo fullscene-box update` | Updates now instead of waiting for the night, showing its progress. A new version starts as soon as no camera is in use |
| `fullscene-box version` | The installed version |

## Removing

- `sudo apt remove fullscene-box` stops the box and keeps its paired phones and cameras.
- `sudo apt purge fullscene-box` also deletes them, together with the package source and its key.
