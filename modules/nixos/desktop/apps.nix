# Every app shared by all desktops, whichever way it is installed.
#
# Flatpak is the default for GUI apps. Use nixpkgs for apps the sandbox gets in
# the way of (editors, terminals, browsers), and `programs.*` when NixOS has a
# module for the app.
#
# Apps tied to one desktop live in that desktop's file, and apps that belong to
# an optional stack (Steam, Wireshark, ...) live in ../features.
{
  config,
  lib,
  pkgs,
  ...
}: {
  config = lib.mkMerge [
    (lib.mkIf config.my.desktop.enable {
      # NixOS modules
      programs = {
        gnome-disks.enable = true;
        kdeconnect.enable = true;
        localsend.enable = true;
        seahorse.enable = true;
      };

      # nixpkgs. Packages prefixed with `unstable.` come from the unstable overlay.
      environment.systemPackages = with pkgs; [
        # Development
        unstable.ghostty
        unstable.intellij-idea
        unstable.vscode
        unstable.zed-editor
        nixd # Nix language server for Zed

        # Internet
        (brave.override {
          commandLineArgs = "--enable-features=WaylandUnscaledTouchpadScrolling";
        })

        # Utilities
        unstable.proton-authenticator
        wl-clipboard # wl-copy/wl-paste for terminal tools. No desktop ships it.
      ];

      # Flathub. Update and cleanup settings are in flatpak.nix.
      services.flatpak.packages = [
        # Communication
        "com.ulduzsoft.Birdtray" # Birdtray
        "com.discordapp.Discord" # Discord
        "im.riot.Riot" # Element
        "ch.protonmail.protonmail-bridge" # Proton Mail Bridge
        "org.mozilla.thunderbird" # Thunderbird

        # Notes and documents
        "io.anytype.anytype" # Anytype
        "io.appflowy.AppFlowy" # AppFlowy
        "org.libreoffice.LibreOffice" # LibreOffice
        "org.gnome.Papers" # Papers
        "org.gnome.SimpleScan" # Simple Scan
        "org.gnome.TextEditor" # Text Editor
        "io.gitlab.liferooter.TextPieces" # Text Pieces

        # Music, video and photos
        "org.gnome.Snapshot" # Camera
        "org.gnome.Decibels" # Decibels
        "org.gnome.Loupe" # Image Viewer
        "io.mpv.Mpv" # mpv
        "com.spotify.Client" # Spotify
        "com.stremio.Stremio" # Stremio
        "org.videolan.VLC" # VLC

        # Graphics and content creation
        "io.github.nokse22.asciidraw" # AsciiDraw
        "net.blockbench.Blockbench" # Blockbench
        "org.gnome.design.Emblem" # Emblem
        "org.gimp.GIMP" # GIMP
        "org.gnome.design.IconLibrary" # Icon Library
        "org.inkscape.Inkscape" # Inkscape
        "org.kde.kdenlive" # Kdenlive
        "com.obsproject.Studio" # OBS Studio
        "com.belmoussaoui.Obfuscate" # Obfuscate
        "io.gitlab.adhami3310.Converter" # Switcheroo
        "io.gitlab.theevilskeleton.Upscaler" # Upscaler
        "org.upscayl.Upscayl" # Upscayl

        # Development
        "com.usebruno.Bruno" # Bruno
        "org.ghidra_sre.Ghidra" # Ghidra
        "org.godotengine.Godot" # Godot

        # Games
        "net.veloren.airshipper" # Airshipper
        "com.usebottles.bottles" # Bottles
        "org.prismlauncher.PrismLauncher" # Prism Launcher

        # Utilities
        "org.gnome.Calculator" # Calculator
        "org.gnome.Characters" # Characters
        "com.belmoussaoui.Decoder" # Decoder
        "io.github.nozwock.Packet" # Packet
        "de.swsnr.pictureoftheday" # Picture of the Day
        "org.stellarium.Stellarium" # Stellarium

        # System
        "org.gnome.FileRoller" # Archive Manager
        "org.gnome.Connections" # Connections
        "com.github.tchx84.Flatseal" # Flatseal
        "org.gnome.font-viewer" # Fonts
        "org.gnome.Logs" # Logs
        "org.gnome.World.PikaBackup" # Pika Backup
        "com.protonvpn.www" # Proton VPN
        "io.github.pwr_solaar.solaar" # Solaar
        "io.github.flattool.Warehouse" # Warehouse
      ];
    })

    # Nautilus is the file manager on niri and GNOME (COSMIC and Plasma have their own).
    (lib.mkIf (builtins.elem config.my.desktop.environment ["niri" "gnome"]) {
      programs.nautilus-open-any-terminal = {
        enable = true;
        terminal = "ghostty";
      };
    })
  ];
}
