{
  description = "anti-rkn-playbook — Ansible-роли для hysteria2 и VLESS + Reality";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            ansible
            ansible-lint
            yamllint
            gnumake
            openssl
          ];

          shellHook = ''
            # коллекции ansible.posix и community.general уже входят в пакет ansible
            root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)

            # чтобы голый ansible/ansible-vault видел секреты, а не только make
            if [ -f "$root/ansible/.vault_pass" ]; then
              export ANSIBLE_VAULT_PASSWORD_FILE="$root/ansible/.vault_pass"
            fi
          '';
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt-rfc-style);
    };
}
