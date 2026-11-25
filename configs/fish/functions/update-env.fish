function update-env --description "update Home Manager, nix-darwin or NixOS, and package managers"
    if type -q home-manager
        echo "----==== Home Manager ====----"
        set -l repo $XDG_CONFIG_HOME/home-manager
        if test -z "$(git -C $repo status --porcelain)"; and test "main" = (git -C $repo branch --show-current)
            git -C $repo pull --ff-only; or return 1
            home-manager switch --flake $repo#$HM_CONFIG_NAME; or return 1
        else
            echo "home-manager is not clean or not in main branch"
            return 1
        end
    end

    if type -q darwin-rebuild
        echo "----==== Nix Darwin ====----"
        set -l repo $XDG_CONFIG_HOME/nix-configs
        if test -z "$(git -C $repo status --porcelain)"; and test "main" = (git -C $repo branch --show-current)
            git -C $repo pull --ff-only; or return 1
            sudo rm -rf /etc/bashrc /etc/zshrc /etc/zshenv
            sudo darwin-rebuild switch --flake $repo#$OS_CONFIG_NAME; or return 1
        else
            echo "nix-configs is not clean or not in main branch"
            return 1
        end
    end

    if type -q brew
        echo "----==== Homebrew ====----"
        # Leave GUI app updates to their own updaters to avoid interrupting work.
        brew upgrade --formula -y; or return 1
    end

    if type -q nixos-rebuild
        echo "----==== NixOS ====----"
        set -l repo $XDG_CONFIG_HOME/nix-configs
        if test -z "$(git -C $repo status --porcelain)"; and test "main" = (git -C $repo branch --show-current)
            git -C $repo pull --ff-only; or return 1
            sudo nixos-rebuild switch --flake $repo#$OS_CONFIG_NAME; or return 1
        else
            echo "nix-configs is not clean or not in main branch"
            return 1
        end
    end

    if type -q paru
        echo "----==== Paru ====----"
        paru -Syu --noconfirm; or return 1
    else if type -q yay
        echo "----==== Yay ====----"
        yay -Syu --noconfirm; or return 1
    else if type -q pacman
        echo "----==== Pacman ====----"
        sudo pacman -Syu --noconfirm; or return 1
    end

    if type -q flatpak
        echo "----==== Flatpak ====----"
        sudo flatpak upgrade -y; or return 1
    end

    if test -d $XDG_DATA_HOME/plum
        echo "----==== Rime Plum ====----"
        git -C $XDG_DATA_HOME/plum pull --ff-only; or return 1
        set -lx rime_frontend fcitx5-rime
        $XDG_DATA_HOME/plum/rime-install luna-pinyin
        $XDG_DATA_HOME/plum/rime-install double-pinyin
        $XDG_DATA_HOME/plum/rime-install emoji
    end
end
