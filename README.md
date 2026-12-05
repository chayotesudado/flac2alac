# Repalac

A small GNOME app that converts a folder of FLAC files to Apple Lossless (ALAC, `.m4a`) for Apple devices, bit for bit.

- Choose or drop a folder (the chooser opens in Downloads), pick where to save, convert, and see what failed
- Searches the folder and all subfolders
- Keeps tags and the front cover image
- Lossless: every file is checked by hashing the decoded audio of the FLAC and the new `.m4a`; a file only counts as done if they match
- Re-running skips files that are already converted; an interrupted run leaves no half-written files
- Keeps running in the background and sends a notification when it finishes
- Follows the GNOME HIG, built with GTK 4 and libadwaita

## Where it saves

- **Music** (default): `~/Music/Artist/Album`, from each file's album artist (or artist) and album tags. Existing artist and album folders are reused, even if their capitalisation differs; missing ones are created. Disc subfolders like `CD1`/`CD2` are kept, and a folder holding several albums is split into one folder per album.
- **Source**: next to the FLAC files.
- **Somewhere Else**: straight into the folder you choose, keeping any subfolders of the source.

## Install

Repalac installs as a Flatpak, so it works on image-based systems like openSUSE Aeon without installing anything on the host. It runs on the GNOME 51 runtime, which already includes Python, libadwaita and FFmpeg:

```bash
gnome/install.sh            # build and install for your user
gnome/install.sh --bundle   # also write gnome/repalac.flatpak to install elsewhere
```

Then open "Repalac" from Activities, or run `flatpak run io.github.chayotesudado.Repalac [folder]`.

The script installs from a local Flatpak repo in `gnome/.flatpak/repo`, added as a user remote named `repalac`, so GNOME Software can refresh it like any other remote. (Installing from a bundle instead leaves a remote with no URL, which makes GNOME Software fail to refresh and hide other installed apps.) If you move or delete this project, remove the remote too, or that problem comes back:

```bash
flatpak uninstall --user io.github.chayotesudado.Repalac
flatpak remote-delete --user repalac
```

The app can read and write your home folder and removable drives (`/run/media`). Folders anywhere else work through the file chooser or drag and drop.

## License

Repalac is free software under the [GNU General Public License v3.0 or later](LICENSE).

It uses [FFmpeg](https://ffmpeg.org) (LGPL 2.1 or later) to decode and encode audio, and is built with [GTK](https://gtk.org), [Libadwaita](https://gnome.pages.gitlab.gnome.org/libadwaita/) and [PyGObject](https://pygobject.gnome.org) (all LGPL 2.1 or later) and [Python](https://www.python.org) (PSF License).
