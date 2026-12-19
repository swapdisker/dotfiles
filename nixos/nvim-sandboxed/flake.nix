# This file was made with the aid of an LLM
# While it was checked against it multiple times for correctness, errors may arise
# Use at your own precaution
{
  description = "Sandboxed Neovim — NixVim + Bubblewrap";

  # Flake inputs — pinned dependencies that this flake pulls in.
  # nixvim follows our nixpkgs to avoid having two different nixpkgs versions
  # in the closure (saves disk space, prevents subtle mismatches).
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixvim, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };

      # The actual editor, built by nixvim from our declarative config.
      # This produces a Neovim binary with all plugins/LSPs/treesitter
      # grammars baked into the /nix/store — nothing is fetched at runtime.
      editor = nixvim.legacyPackages.${system}.makeNixvimWithModule {
        inherit pkgs;
        module = import ./config.nix;
      };

      # Minimal PATH for the sandboxed environment.
      # We explicitly list only what the editor needs instead of inheriting
      # the host's $PATH, which would leak host environment details and
      # potentially reference paths that don't exist inside the sandbox.
      sandboxPath = builtins.concatStringsSep ":" [
        "${editor}/bin"             # nvim itself
        "${pkgs.coreutils}/bin"     # basic unix utilities
        "${pkgs.wl-clipboard}/bin"  # wl-copy / wl-paste for clipboard
      ];

      # Sandbox builder — takes `allowNet` and returns a shell-script package.
      # Called twice below to produce both the no-net default and the online variant.
      mkSandboxed = { allowNet ? false }:
        let
          # Network-related bwrap flags, extracted so the main invocation
          # stays readable. Empty string when networking is disabled.
          netFlags = if allowNet then ''
            --share-net \
            --ro-bind /etc/resolv.conf /etc/resolv.conf \
            --ro-bind-try /etc/ssl        /etc/ssl \
            --ro-bind-try /etc/static/ssl /etc/static/ssl \
            --ro-bind-try /etc/pki        /etc/pki \
          '' else "";
        in pkgs.writeShellScriptBin
          # Binary is named "nvim" by default, "nvim-online" when net is allowed.
          "nvim${if allowNet then "-online" else ""}"
        ''
          set -euo pipefail

          # Resolve the project directory. We look at the last argument and
          # decide what to bind into the sandbox:
          #   - If it's a flag (starts with -), fall back to $PWD.
          #     We can't distinguish flag-values (nvim -c "cmd") from flags
          #     without a full argument parser, so this is a safe fallback.
          #   - If it's an existing file, bind its parent directory.
          #   - If it's an existing directory, bind it.
          #   - If it doesn't exist (new file), bind the parent if that exists.
          #   - Otherwise, fall back to $PWD.
          if [ $# -gt 0 ]; then
            LAST="''${!#}"
            case "$LAST" in
              -*|"")
                PROJECT_DIR="$(pwd)"
                ;;
              *)
                if [ -e "$LAST" ]; then
                  PROJECT_DIR="$(${pkgs.coreutils}/bin/realpath -- "$LAST")"
                  if [ ! -d "$PROJECT_DIR" ]; then
                    PROJECT_DIR="$(${pkgs.coreutils}/bin/dirname -- "$PROJECT_DIR")"
                  fi
                else
                  # File doesn't exist yet — bind its parent so nvim can create it.
                  PARENT="$(${pkgs.coreutils}/bin/dirname -- "$LAST")"
                  if [ -d "$PARENT" ]; then
                    PROJECT_DIR="$(${pkgs.coreutils}/bin/realpath -- "$PARENT")"
                  else
                    PROJECT_DIR="$(pwd)"
                  fi
                fi
                ;;
            esac
          else
            PROJECT_DIR="$(pwd)"
          fi

          # Wayland socket path — needed for clipboard via wl-copy / wl-paste.
          # Some compositors set WAYLAND_DISPLAY to an absolute path instead
          # of a socket name, so handle both cases.
          WAYLAND="''${WAYLAND_DISPLAY:-wayland-0}"
          XDG="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
          case "$WAYLAND" in
            /*) WAYLAND_SOCK="$WAYLAND" ;;
            *)  WAYLAND_SOCK="$XDG/$WAYLAND" ;;
          esac

          # Launch nvim inside a bubblewrap sandbox.
          #
          # The security model:
          #   - Drop all namespaces (--unshare-all), optionally re-share network
          #   - Only the project directory is writable
          #   - Home directory is a throwaway tmpfs, wiped every session
          #   - /nix/store is read-only (the editor and its deps live there)
          #   - No access to SSH keys, browser data, or anything outside project
          exec ${pkgs.bubblewrap}/bin/bwrap \
            --die-with-parent \
            --unshare-all \
            \
            ${netFlags}\
            `# The nix store — everything the editor needs lives here` \
            --ro-bind /nix/store /nix/store \
            \
            `# User/group info so nvim doesn't complain about missing identity` \
            --ro-bind /etc/passwd /etc/passwd \
            --ro-bind /etc/group  /etc/group \
            \
            `# NixOS-specific: terminfo, locale data, and locale archive` \
            --ro-bind-try /run/current-system/sw/share/terminfo \
                          /run/current-system/sw/share/terminfo \
            --ro-bind-try /run/current-system/sw/share/locale \
                          /run/current-system/sw/share/locale \
            --ro-bind-try /run/current-system/sw/share/X11 \
                          /run/current-system/sw/share/X11 \
            --ro-bind-try /run/current-system/sw/lib/locale \
                          /run/current-system/sw/lib/locale \
            \
            `# Wayland clipboard — rw socket for wl-copy, tmpfs for runtime dir` \
            --tmpfs "$XDG" \
            --bind-try "$WAYLAND_SOCK" "$WAYLAND_SOCK" \
            \
            `# Environment so the terminal renders correctly` \
            --setenv TERM  "''${TERM:-xterm-256color}" \
            --setenv LANG  "''${LANG:-en_US.UTF-8}" \
            --setenv HOME  "/tmp/nvim-home" \
            --setenv PATH  "${sandboxPath}" \
            --setenv WAYLAND_DISPLAY "$WAYLAND" \
            --setenv XDG_RUNTIME_DIR "$XDG" \
            --setenv LOCALE_ARCHIVE "''${LOCALE_ARCHIVE:-/run/current-system/sw/lib/locale/locale-archive}" \
            \
            `# Throwaway home and tmp — wiped every session` \
            --tmpfs /tmp \
            --dir   /tmp/nvim-home \
            \
            `# Your project — the only place nvim can write` \
            --bind  "$PROJECT_DIR" "$PROJECT_DIR" \
            --chdir "$PROJECT_DIR" \
            \
            `# Process and device access (needed for basic nvim operation)` \
            --proc /proc \
            --dev  /dev \
            \
            -- \
            ${editor}/bin/nvim "$@"
        '';

      # Three variants of the editor:
      #   sandboxed — the secure default (no network, tight sandbox)
      #   online    — same sandbox but with network access (for LSPs that
      #               need to fetch, AI plugins, etc.)
      #   bare      — no sandbox at all; escape hatch when something breaks
      sandboxed = mkSandboxed { allowNet = false; };
      #online    = mkSandboxed { allowNet = true; };
      #bare      = pkgs.writeShellScriptBin "nvim-unsandboxed-unsafe" ''
      #  exec ${editor}/bin/nvim "$@"
      #
      #  '';

    in {
      # Flake packages — what `nix build .#<n>` produces.
      packages.${system} = {
        default = sandboxed;   # nvim                       — sandboxed, no network
        #   online  = online;      # nvim-online                — sandboxed, has network
        #bare    = bare;        # nvim-unsandboxed-unsafe    — no sandbox
      };

      # Overlay — lets other flakes pull these packages in as attribute overrides.
      overlays.default = _: _: {
        neovim                    = sandboxed;
        #neovim-online             = online;
        #neovim-unsandboxed-unsafe = bare;
      };
    };
}
