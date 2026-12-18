# AlmaLinux 9 distrobox for building and running ALICE software (O2, O2Physics,
# QC, JAliEn...). Edit sources on the host; build and run inside the container.
#
#   alice-container setup    create the container (if missing) + install deps
#   alice-container update   update all packages inside (incl. alibuild)
#   alice-container enter    shell inside the container
#   alice-container remove   delete the container (~/alice is untouched)
#
# Dependencies follow the official prerequisites page:
#   https://alice-doc.github.io/alice-analysis-tutorial/building/prereq-alma9.html
{ ... }:
{
  flake.modules.homeManager.alice =
    { pkgs, ... }:
    let
      # Runs as root inside the container. The host's /nix/store is mounted
      # read-only into the container, so it can run straight from there.
      provision = pkgs.writeShellScript "alice-container-provision" ''
        set -euo pipefail

        dnf install -y dnf-plugins-core \
          https://dl.fedoraproject.org/pub/epel/epel-release-latest-9.noarch.rpm
        dnf update -y
        crb enable
        dnf group install -y 'Development Tools'

        cat > /etc/yum.repos.d/alice-system-deps.repo <<'EOF'
        [alice-system-deps]
        name=alice-system-deps
        baseurl=https://s3.cern.ch/swift/v1/alibuild-repo/RPMS/o2-full-deps_el9.x86-64/
        enabled=1
        gpgcheck=0
        EOF
        dnf update -y
        # entr: used by the tmuxp build windows
        dnf install -y alice-o2-full-deps alibuild entr

        # Environment for every login shell in the container (bash and zsh;
        # Alma's /etc/zprofile sources /etc/profile).
        cat > /etc/profile.d/alice.sh <<'EOF'
        export ALICE="$HOME/alice"
        export ALIBUILD_WORK_DIR="$ALICE/sw"
        eval "$(alienv shell-helper)"
        EOF
      '';

      alice-container = pkgs.writeShellScriptBin "alice-container" ''
        set -euo pipefail
        name="''${ALICE_CONTAINER:-alice}"
        image="quay.io/almalinuxorg/almalinux:9"

        exists() { ${pkgs.podman}/bin/podman container exists "$name"; }

        case "''${1:-setup}" in
          setup)
            if exists; then
              echo "container '$name' exists, (re)installing dependencies"
            else
              # /nix/store:ro makes home-manager's dotfile symlinks (zshrc,
              # gitconfig, nvim) resolve inside the container. Nix binaries
              # stay off PATH there, so they can't leak into ALICE builds.
              distrobox create --yes --name "$name" --image "$image" \
                --volume /nix/store:/nix/store:ro
            fi
            distrobox enter "$name" -- sudo ${provision}
            mkdir -p "$HOME/alice"
            echo
            echo "done. next steps:"
            echo "  distrobox enter $name"
            echo "  cd ~/alice && aliBuild init O2Physics@master   # once"
            echo "  aliBuild build O2Physics --defaults o2"
            ;;
          update)
            distrobox enter "$name" -- sudo dnf update -y
            ;;
          enter)
            exec distrobox enter "$name"
            ;;
          remove)
            distrobox rm --force "$name"
            ;;
          *)
            echo "usage: alice-container [setup|update|enter|remove]" >&2
            exit 1
            ;;
        esac
      '';
    in
    {
      home.packages = [ alice-container ];
    };
}
