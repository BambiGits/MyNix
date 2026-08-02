
{ config, pkgs, inputs, ... }: {
  imports = [
    inputs.niri.homeModules.niri
  ];


  home.username = "lil_nix";
  home.homeDirectory = "/home/lil_nix";
  
  # Pin to a valid version layout matching your current NixOS channel
  home.stateVersion = "26.05"; 

  fonts.fontconfig.enable = true; 

  #----- TERMINAL / KITTY -----#
  programs.kitty = {
    enable = true;
    settings = {
      background_opacity = "0.6";
    };
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      line_break.disabled = true;
      character = {
        success_symbol = "[➜](bold green)";
        error_symbol = "[➜](bold red)";
      };
      directory = {
        style = "bold blue";
      };
    };
  };

  programs.fish = {
    enable = true;
        shellAliases = {
      # Unified Flake commands
      rs = "nixos-rebuild switch --flake /home/lil_nix/MyNix#lil_nix";
      ra = "nix flake update --flake /home/lil_nix/MyNix && sudo nixos-rebuild switch --flake /home/lil_nix/MyNix#lil_nix";
      rh = "nix run github:nix-community/home-manager/master -- switch --flake /home/lil_nix/MyNix#lil_nix";

      # Quick Edits
      conf = "nvim /home/lil_nix/MyNix/configuration.nix";
      home = "nvim /home/lil_nix/MyNix/home.nix";
      flake = "nvim /home/lil_nix/MyNix/flake.nix";

      # Garbage Cleanup
      clean = "sudo nix-collect-garbage -d && nix-collect-garbage -d";
    };
  };

  #----- XDG / MIME Defaults -----#
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/plain" = [ "kate.desktop" ];
      "inode/directory" = [ "dolphin.desktop" ];
      "application/pdf" = [ "okular.desktop" ];
      "image/png" = [ "gwenview.desktop" ];
      "image/jpeg" = [ "gwenview.desktop" ];
      "video/mp4" = [ "vlc.desktop" ];
    };
  };

  # Force Dark Mode for Qt (Dolphin, Kate, etc.)
  qt = {
    enable = true;
    platformTheme.name = "kvantum"; 
    style.name = "kvantum";
  };

  # Force Dark Mode for GTK
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
  };

  # Force KDE/Qt globals to be Dark
  xdg.configFile."kdeglobals".text = ''
    [General]
    ColorScheme=BreezeDark

    [Colors:Window]
    BackgroundNormal=24,24,24
    ForegroundNormal=231,231,231

    [Colors:View]
    BackgroundNormal=24,24,24
    ForegroundNormal=231,231,231

    [Icons]
    Theme=Papirus-Dark
  '';

home.packages = [
  pkgs.libnotify
  pkgs.nerd-fonts.jetbrains-mono 
  pkgs.nerd-fonts.hurmit
  pkgs.font-awesome              
  pkgs.wireplumber
  pkgs.shared-mime-info
  pkgs.psmisc
  # Just the core Kvantum theme engine for Qt apps on Wayland
  pkgs.kdePackages.qtstyleplugin-kvantum 
  pkgs.kdePackages.breeze-icons # Keeps Dolphin icons sharp
  pkgs.gcc
  pkgs.tree-sitter
  ];

  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink "/home/lil_nix/MyNix/nvim";

  home.file = {};
# Clean up your session variables:
  home.sessionVariables = {
    XDG_SESSION_TYPE = "niri";
    CURSOR_INVISIBLE = "0";
    QT_QPA_PLATFORM = "wayland"; # Force Qt apps to run in native Wayland mode
    QT_QPA_PLATFORMTHEME = "kvantum";
  };
  programs.home-manager.enable = true;
  
  programs.vesktop = {
    enable = true;
    };
  
  # Enable udiskie to auto-mount drives on insertion
  services.udiskie = {
    enable = true;
    tray = "auto"; # Displays a tray icon to safely unmount/eject
    settings = {
      program_options = {
        # Replace with your actual file manager executable if desired
        file_manager = "${pkgs.nautilus}/bin/nautilus"; 
      };
    };
  };
# Add this inside your /home/lil_nix/MyNix/home.nix file
#systemd.user.services.noctalia-shell = {
#  Unit = {
#    Description = "Noctalia Wayland Desktop Shell";
#    Documentation = [ "https://docs.noctalia.dev" ];
#    After = [ "graphical-session.target" ];
#    PartOf = [ "graphical-session.target" ];
#  };
#
#  Service = {
#    # This automatically finds and launches the binary from your configuration
#    ExecStart = "${pkgs.noctalia-shell}/bin/noctalia-shell"; 
#    Restart = "on-failure";
#    RestartSec = 1;
#  };
#
#  Install = {
#    WantedBy = [ "graphical-session.target" ];
#  };
#};

 programs.zed-editor = {
  enable = true;
  extensions = [ "nix" "toml" "rust" ];
  userSettings = {
    theme = {
      mode = "system";
      dark = "One Dark";
      light = "One Light";
    };
    hour_format = "hour24";
    vim_mode = false;
  };
};

nix.settings = {
  extra-substituters = [ "https://niri.cachix.org" ];
  extra-trusted-public-keys = [ "niri.cachix.org-1:Wv0OmO7PsuocRKzfZe1r8L3bYSap2S23zD8z+vZMAIY=" ];
};

programs.niri = {
  enable = true;
   settings = {
    # --------------------------------------------------------------------------
    # STARTUP APPLICATIONS
    # Runs these commands automatically when Niri starts.
    # --------------------------------------------------------------------------
    spawn-at-startup = [
      # Noctalia Shell: The top bar and desktop shell.
      # ⚠️ IMPORTANT: If you also have a systemd service for this, remove this line to avoid double-launching (which causes gaps).
      { command = [ "noctalia-shell" ]; }
      
      # Waybar: The status bar at the bottom (or top, depending on config).
      { command = [ "waybar" ]; }
      
      # Environment Sync: Ensures Wayland variables are available to systemd services.
      { command = [ "systemctl" "--user" "import-environment" "WAYLAND_DISPLAY" "XDG_CURRENT_DESKTOP" ]; }
      
      # D-Bus Activation: Updates the D-Bus environment for apps launched later.
      # Note: Fixed typo from your original config (DEKTOP -> DESKTOP).
      { command = [ "dbus-update-activation-environment" "--systemd" "WAYLAND_DISPLAY" "XDG_CURRENT_DESKTOP=niri" ]; }
      
      # XWayland Satellite: Allows legacy X11 apps to run smoothly on Wayland.
      { command = [ "xwayland-satellite" ]; }
    ];

    # --------------------------------------------------------------------------
    # INPUT DEVICES
    # Configuration for keyboards, touchpads, mice, and trackpoints.
    # --------------------------------------------------------------------------
    input = {
      # --- Keyboard ---
      keyboard = {
        xkb = {
          # Add layout = "us"; options = "caps:escape"; here if you need them.
          # Currently empty, so it uses system defaults.
        };
        numlock = true; # Automatically turns NumLock on at startup.
      };

      # --- Touchpad ---
      touchpad = {
        tap = true;                # Enable "tap-to-click" (tapping acts as a mouse click).
        "natural-scroll" = true;      # "Mac-like" scrolling (content moves with finger direction).
        "accel-speed" = 0.2;          # Pointer speed (-1.0 slow to 1.0 fast).
        
        # dwt = true;             # Disable-While-Typing: Prevents accidental clicks while typing.
        # dwtp = true;            # Disable-While-Trackpointing: Ignores touchpad if using the nub.
        # drag = false;           # Tap-and-drag: Tap, lift, tap again to drag without holding.
        # dragLock = true;        # Drag Lock: Keeps dragging active even if finger lifts briefly.
        # accelProfile = "flat";  # "flat" = 1:1 movement (good for gaming), "adaptive" = default.
        # scrollMethod = "two-finger"; # How to scroll: "two-finger", "edge", or "no-scroll".
        # disabledOnExternalMouse = true; # Auto-disables touchpad when a USB mouse is connected.
      };

      # --- External Mouse ---
      mouse = {
        # naturalScroll = true;   # Invert scroll direction for external mice.
        # accelSpeed = 0.2;       # Pointer speed for external mice.
        # accelProfile = "flat";  # Acceleration profile for external mice.
        # scrollMethod = "no-scroll"; # Disable scrolling or set to "two-finger"/"edge".
      };

      # --- Trackpoint (The red nub on ThinkPads) ---
      trackpoint = {
        # naturalScroll = true;   # Invert scroll direction for trackpoint.
        # accelSpeed = 0.2;       # Pointer speed for trackpoint.
        # accelProfile = "flat";  # Acceleration profile.
        # scrollMethod = "on-button-down"; # Hold a button (usually middle) to scroll.
        # scrollButton = 273;     # Button code to hold for scrolling (273 = Middle).
        # scrollButtonLock = true;# Toggle scroll mode on/off with one press.
        # middleEmulation = true; # Left+Right click simultaneously = Middle Click.
      };

      # --- Focus Follows Mouse ---
      # Moves focus to the window under the cursor automatically.
      "focus-follows-mouse" = {
        enable = true;            # Turn on focus-follows-mouse.
        "max-scroll-amount" = "10%";  # Prevents accidental focus changes when scrolling near edges.
      };
    };

    # --------------------------------------------------------------------------
    # OUTPUTS (MONITORS)
    # Configuration for specific screens.
    # --------------------------------------------------------------------------
    # outputs = {
    #   "eDP-1" = {
    #     # Force a specific resolution and refresh rate.
    #     mode = "1920x1080@120.030";
    #     
    #     # Scale UI elements (2.0 = 200% size, good for HiDPI).
    #     scale = 2.0;
    #     
    #     # Rotation: "normal", "90", "180", "270", "flipped", etc.
    #     transform = "normal";
    #     
    #     # Position in the virtual desktop (x, y coordinates).
    #     position = { x = 1280; y = 0; };
    #   };
    # };

    # --------------------------------------------------------------------------
    # LAYOUT & APPEARANCE
    # Controls window gaps, borders, shadows, and column widths.
    # --------------------------------------------------------------------------
    layout = {
      gaps = 14; # Space in pixels between windows.
      "center-focused-column" = "never"; # Don't auto-center the focused column ("always", "never", "on-overflow").
      
      # Preset widths for cycling through column sizes (Mod+H/J or similar).
      "preset-column-widths" = [
        { proportion = 0.33333; } # 1/3 screen width
        { proportion = 0.5; }     # 1/2 screen width
        { proportion = 0.66667; } # 2/3 screen width
      ];
      
      "default-column-width" = { proportion = 0.5; }; # Start new windows at 50% width.

    # Focus Ring: The colored border around the *focused* window.
    "focus-ring" = {
      enable = true; # Explicitly enable the focus ring
      width = 4;
      active = {
        color = "#7fc8ff"; # Color when focused (light blue).
      };
      inactive = {
        color = "#505050"; # Color for unfocused windows.
      };
    };

  # Window Border: An *additional* border outside the focus ring.
      "border" = {
        enable = false; # Set to true to enable.
        width = 4;
        active = {
          color = "#ffc87f"; # Orange when focused.
        };
        inactive = {
          color = "#505050"; # Gray when unfocused.
        };
        # Note: Niri natively handles 'urgent' inside the focus-ring or border blocks
        # using the same structured format.
        urgent = {
        color = "#9b0000"; # Red when an app needs attention.
        };
      };


      # Drop Shadow: Adds depth to windows.
      shadow = {
        softness = 30;             # How blurry the shadow edge is.
        spread = 5;                # How far the shadow extends.
        offset = { x = 0; y = 5; };# Shift shadow down by 5px.
        color = "#0007";           # Black with low opacity (last 2 digits = alpha).
      };

      # Struts: Reserve space at screen edges (usually for bars).
      # If Noctalia/Waybar isn't auto-reserving space, you can force it here.
      struts = {
        # left = 2;   # Reserve 2px on the left.
        # right = 2;  # Reserve 2px on the right.
        # top = 2;    # Reserve 2px on the top (fixes gaps behind top bar).
        # bottom = 2; # Reserve 2px on the bottom.
      };
    };

    # --------------------------------------------------------------------------
    # GENERAL SETTINGS
    # --------------------------------------------------------------------------
    "hotkey-overlay" = {}; # Shows an on-screen overlay when you press modifier keys (Mod). Empty = defaults.
    # preferNoCsd = true; # Ask apps to hide their own titlebars (Client-Side Decorations) for a cleaner look.
    
    # Where to save screenshots taken with Mod+Print (or similar).
    # %Y-%m-%d %H-%M-%S creates a timestamped filename.
    "screenshot-path" = "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png";

    # Animations: Controls the speed of window open/close/move animations.
    animations = {
      slowdown = 0.7; # 1.0 = normal speed, <1.0 = slower, >1.0 = faster.
    };

    # --------------------------------------------------------------------------
    # WINDOW RULES
    # Special behaviors for specific applications.
    # --------------------------------------------------------------------------
    "window-rules" = [


      # Rule 3: Password Managers (Security)
      # Prevents these apps from being captured in screenshots or screen sharing.
      # Uncomment the lines below to enable.
      # {
      #   match = { appId = "^org\\.keepassxc\\.KeePassXC$"; };
      #   blockOutFrom = [ "screen-capture" ]; # Blocks OBS, Zoom, and screenshot tools.
      # }
      # {
      #   match = { appId = "^org\\.gnome\\.World\\.Secrets$"; };
      #   blockOutFrom = [ "screen-capture" ];
      # }

      # Rule 4: Rounded Corners (Cosmetic)
      # Applies rounded corners to all windows (or specific ones if you add a match).
      # {
      #   match = {}; # Empty match applies to ALL windows.
      #   geometryCornerRadius = 12; # Radius in pixels.
      #   clipToGeometry = true;     # Ensures content doesn't spill out of the rounded corners.
      # }
    ];
    # --------------------------------------------------------------------------
    # KEY BINDS
    # Keyboard shortcuts. Mod is usually the Super/Windows key.
    # --------------------------------------------------------------------------
    binds = with config.lib.niri.actions; {

      # Show the hotkey overlay (cheat sheet)
      "Mod+Shift+Slash" = { action = show-hotkey-overlay; };

      # Open Terminal (kitty)
      "Mod+T" = {
        action.spawn = [ "kitty" ];
        hotkey-overlay.title = "Open a Terminal: kitty";
      };

      # Toggle Application Launcher (Noctalia)
      "Mod+D" = {
        action.spawn = [ "noctalia-shell" "ipc" "call" "launcher" "toggle" ];
        hotkey-overlay.title = "Run Application Launcher";
      };

      # Lock Screen
      "Super+Alt+L" = {
        action.spawn = [ "swaylock" ];
        hotkey-overlay.title = "Lock the Screen: swaylock";
      };

      # Toggle Screen Reader (Orca)
      # Note: spawn-sh runs a shell command string.
      "Super+Alt+S" = {
        action.spawn-sh = "pkill orca || exec orca";
        allow-when-locked = true;
        hotkey-overlay.hidden = true; # No overlay text
      };

      # --- Media Keys (Volume, Brightness, Playback) ---
      # These work even when the screen is locked.

      # Volume Up
      "XF86AudioRaiseVolume" = {
        action.spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1+ -l 1.0";
        allow-when-locked = true;
      };

      # Volume Down
      "XF86AudioLowerVolume" = {
        action.spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1-";
        allow-when-locked = true;
      };

      # Mute/Unmute Audio
      "XF86AudioMute" = {
        action.spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        allow-when-locked = true;
      };

      # Mute/Unmute Microphone
      "XF86AudioMicMute" = {
        action.spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
        allow-when-locked = true;
      };

      # Play/Pause Music
      "XF86AudioPlay" = {
        action.spawn-sh = "playerctl play-pause";
        allow-when-locked = true;
      };

      # Stop Music
      "XF86AudioStop" = {
        action.spawn-sh = "playerctl stop";
        allow-when-locked = true;
      };

      # Previous Track
      "XF86AudioPrev" = {
        action.spawn-sh = "playerctl previous";
        allow-when-locked = true;
      };

      # Next Track
      "XF86AudioNext" = {
        action.spawn-sh = "playerctl next";
        allow-when-locked = true;
      };

      # Brightness Up
      "XF86MonBrightnessUp" = {
        action.spawn = [ "brightnessctl" "--class=backlight" "set" "+10%" ];
        allow-when-locked = true;
      };

      # Brightness Down
      "XF86MonBrightnessDown" = {
        action.spawn = [ "brightnessctl" "--class=backlight" "set" "10%-" ];
        allow-when-locked = true;
      };
      # --------------------------------------------------------------------------
      # --------------------------------------------------------------------------
      # WORKSPACE NAVIGATION
      # --------------------------------------------------------------------------
      "Mod+1" = { action = focus-workspace 1; };
      "Mod+2" = { action = focus-workspace 2; };
      "Mod+3" = { action = focus-workspace 3; };
      "Mod+4" = { action = focus-workspace 4; };
      "Mod+5" = { action = focus-workspace 5; };
      "Mod+6" = { action = focus-workspace 6; };
      "Mod+7" = { action = focus-workspace 7; };
      "Mod+8" = { action = focus-workspace 8; };
      "Mod+9" = { action = focus-workspace 9; };

      # --------------------------------------------------------------------------
      # MOVE WINDOWS TO WORKSPACE
      # --------------------------------------------------------------------------
      "Mod+Ctrl+1" = {
        action.spawn-sh = "niri msg action move-column-to-workspace 1";
      };
      "Mod+Ctrl+2" = {
        action.spawn-sh = "niri msg action move-column-to-workspace 2";
      };
      "Mod+Ctrl+3" = {
        action.spawn-sh = "niri msg action move-column-to-workspace 3";
      };
      "Mod+Ctrl+4" = {
        action.spawn-sh = "niri msg action move-column-to-workspace 4";
      };
      "Mod+Ctrl+5" = {
        action.spawn-sh = "niri msg action move-column-to-workspace 5";
      };
      "Mod+Ctrl+6" = {
        action.spawn-sh = "niri msg action move-column-to-workspace 6";
      };
      "Mod+Ctrl+7" = {
        action.spawn-sh = "niri msg action move-column-to-workspace 7";
      };
      "Mod+Ctrl+8" = {
        action.spawn-sh = "niri msg action move-column-to-workspace 8";
      };
      "Mod+Ctrl+9" = {
        action.spawn-sh = "niri msg action move-column-to-workspace 9";
      };         # --------------------------------------------------------------------------
      # COLUMN & WINDOW MANAGEMENT
      # --------------------------------------------------------------------------
      "Mod+BracketLeft"  = { action = consume-or-expel-window-left; };
      "Mod+BracketRight" = { action = consume-or-expel-window-right; };
      "Mod+Comma"        = { action = consume-window-into-column; };
      "Mod+Period"       = { action = expel-window-from-column; };

      # Resize & Presets
      "Mod+R"              = { action = switch-preset-column-width; };
      "Mod+Shift+R"        = { action = switch-preset-column-width-back; };
      "Mod+Ctrl+Shift+R"   = { action = switch-preset-window-height; };
      "Mod+Ctrl+R"         = { action = reset-window-height; };
      "Mod+Minus"          = { action = set-column-width "-10%"; };
      "Mod+Equal"          = { action = set-column-width "+10%"; };
      "Mod+Shift+Minus"    = { action = set-window-height "-10%"; };
      "Mod+Shift+Equal"    = { action = set-window-height "+10%"; };   

      # Layout Modes
      "Mod+F"             = { action = maximize-column; };
      "Mod+Shift+F"       = { action = fullscreen-window; };
      "Mod+Ctrl+F"        = { action = expand-column-to-available-width; };
      "Mod+W"             = { action = toggle-column-tabbed-display; };
      "Mod+C"             = { action = center-column; };
      "Mod+Ctrl+C"        = { action = center-visible-columns; };

      # Floating Mode
      "Mod+V"       = { action = toggle-window-floating; };
      "Mod+Shift+V" = { action = switch-focus-between-floating-and-tiling; };

      # --------------------------------------------------------------------------
      # SCREENSHOTS
      # Uses spawn-sh to run the screenshot command
      # --------------------------------------------------------------------------

      # Note: Replaced 'screenshot' action with grimblast command as 'screenshot' action requires a path config or external tool.
      # If you have 'screenshot-path' set in settings, you can try: action.screenshot; (if supported by flake version)
      # Otherwise, using grimblast or slurp+grim is standard. 
      # Let's stick to the raw action if your niri version supports it directly:
      # Screenshots
      "Print" = {
        action.spawn-sh = "niri msg action screenshot";
      };
      "Ctrl+Print" = {
        action.spawn-sh = "niri msg action screenshot-screen";
      };
      "Alt+Print" = {
        action.spawn-sh = "niri msg action screenshot-window";
      };   

      # --------------------------------------------------------------------------
      # SYSTEM & QUIT
      # --------------------------------------------------------------------------
      "Mod+Escape" = { 
        action = toggle-keyboard-shortcuts-inhibit; 
        allow-inhibiting = false; 
      };
      "Mod+Shift+E" = { action = quit; };
      "Mod+O" = {
        action = toggle-overview;
        repeat = false; # Prevents rapid toggling when holding the key
      };
      "Mod+Q" = {
        action = close-window;
        repeat = false;
      };   

      # Arrow Keys
      "Mod+Left"  = { action = focus-column-left; };
      "Mod+Right" = { action = focus-column-right; };
      "Mod+Up"    = { action = focus-window-up; };
      "Mod+Down"  = { action = focus-window-down; };

      # Vim-style (HJKL)
      "Mod+H" = { action = focus-column-left; };
      "Mod+L" = { action = focus-column-right; };
      "Mod+K" = { action = focus-window-up; };
      "Mod+J" = { action = focus-window-down; };

      # --------------------------------------------------------------------------
      # MOVE COLUMNS & WINDOWS
      # Rearranging layout
      # --------------------------------------------------------------------------
      # Arrow Keys
      "Mod+Ctrl+Left"  = { action = move-column-left; };
      "Mod+Ctrl+Right" = { action = move-column-right; };
      "Mod+Ctrl+Up"    = { action = move-window-up; };
      "Mod+Ctrl+Down"  = { action = move-window-down; };

      # Vim-style
      "Mod+Ctrl+H" = { action = move-column-left; };
      "Mod+Ctrl+L" = { action = move-column-right; };
      "Mod+Ctrl+K" = { action = move-window-up; };
      "Mod+Ctrl+J" = { action = move-window-down; };

      # First/Last Column
      "Mod+Home"      = { action = focus-column-first; };
      "Mod+End"       = { action = focus-column-last; };
      "Mod+Ctrl+Home" = { action = move-column-to-first; };
      "Mod+Ctrl+End"  = { action = move-column-to-last; };

      # --------------------------------------------------------------------------
      # MONITOR MANAGEMENT
      # Moving focus and windows between screens
      # --------------------------------------------------------------------------
      # Focus Monitor (Arrow Keys)
      "Mod+Shift+Left"  = { action = focus-monitor-left; };
      "Mod+Shift+Right" = { action = focus-monitor-right; };
      "Mod+Shift+Up"    = { action = focus-monitor-up; };
      "Mod+Shift+Down"  = { action = focus-monitor-down; };

      # Focus Monitor (Vim-style)
      "Mod+Shift+H" = { action = focus-monitor-left; };
      "Mod+Shift+L" = { action = focus-monitor-right; };
      "Mod+Shift+K" = { action = focus-monitor-up; };
      "Mod+Shift+J" = { action = focus-monitor-down; };

      # Move Column to Monitor (Arrow Keys)
      "Mod+Shift+Ctrl+Left"  = { action = move-column-to-monitor-left; };
      "Mod+Shift+Ctrl+Right" = { action = move-column-to-monitor-right; };
      "Mod+Shift+Ctrl+Up"    = { action = move-column-to-monitor-up; };
      "Mod+Shift+Ctrl+Down"  = { action = move-column-to-monitor-down; };

      # Move Column to Monitor (Vim-style)
      "Mod+Shift+Ctrl+H" = { action = move-column-to-monitor-left; };
      "Mod+Shift+Ctrl+L" = { action = move-column-to-monitor-right; };
      "Mod+Shift+Ctrl+K" = { action = move-column-to-monitor-up; };
      "Mod+Shift+Ctrl+J" = { action = move-column-to-monitor-down; };

      # --------------------------------------------------------------------------
      # WORKSPACE NAVIGATION
      # Switching and moving workspaces
      # --------------------------------------------------------------------------
      # Focus Workspace (PageUp/Down & UI)
      "Mod+Page_Down" = { action = focus-workspace-down; };
      "Mod+Page_Up"   = { action = focus-workspace-up; };
      "Mod+U"         = { action = focus-workspace-down; };
      "Mod+I"         = { action = focus-workspace-up; };

      # Move Column to Workspace (PageUp/Down & UI)
      "Mod+Ctrl+Page_Down" = { action = move-column-to-workspace-down; };
      "Mod+Ctrl+Page_Up"   = { action = move-column-to-workspace-up; };
      "Mod+Ctrl+U"         = { action = move-column-to-workspace-down; };
      "Mod+Ctrl+I"         = { action = move-column-to-workspace-up; };

      # Move Entire Workspace (Reorder)
      "Mod+Shift+Page_Down" = { action = move-workspace-down; };
      "Mod+Shift+Page_Up"   = { action = move-workspace-up; };
      "Mod+Shift+U"         = { action = move-workspace-down; };
      "Mod+Shift+I"         = { action = move-workspace-up; };

      # --------------------------------------------------------------------------
      # MOUSE WHEEL BINDS
      # Scrolling to navigate
      # --------------------------------------------------------------------------
      # Scroll to Change Workspace
      "Mod+WheelScrollDown" = {
        action = focus-workspace-down;
        cooldown-ms = 150; # Prevents scrolling too fast
      };
      "Mod+WheelScrollUp" = {
        action = focus-workspace-up;
        cooldown-ms = 150;
      };

      # Scroll to Move Column to Workspace
      "Mod+Ctrl+WheelScrollDown" = {
        action = move-column-to-workspace-down;
        cooldown-ms = 150;
      };
      "Mod+Ctrl+WheelScrollUp" = {
        action = move-column-to-workspace-up;
        cooldown-ms = 150;
      };

      # Scroll to Focus/Move Column (Horizontal)
      "Mod+WheelScrollRight" = { action = focus-column-right; };
      "Mod+WheelScrollLeft"  = { action = focus-column-left; };
      "Mod+Ctrl+WheelScrollRight" = { action = move-column-right; };
      "Mod+Ctrl+WheelScrollLeft"  = { action = move-column-left; };

      # Shift+Scroll to Focus/Move Column (Vertical mapping to Horizontal action)
      "Mod+Shift+WheelScrollDown" = { action = focus-column-right; };
      "Mod+Shift+WheelScrollUp"   = { action = focus-column-left; };
      "Mod+Ctrl+Shift+WheelScrollDown" = { action = move-column-right; };
      "Mod+Ctrl+Shift+WheelScrollUp"   = { action = move-column-left; };
    };
  };
};
}
