{
  pkgs,
  ...
}:
let
  treefmtConfig = pkgs.writeText "treefmt.toml" ''
    excludes = [
      "*.lock",
      ".gitignore",
    ]

    [formatter.nixfmt]
    command = "nixfmt"
    includes = ["*.nix"]

    # odinfmt formats one path per call; treefmt passes a batch.
    [formatter.odinfmt]
    command = "bash"
    options = ["-c", 'rc=0; for f; do odinfmt -w "$f" || rc=1; done; exit $rc', "odinfmt"]
    includes = ["*.odin"]

    [formatter.shfmt]
    command = "shfmt"
    options = ["-w", "-i", "2", "-s"]
    includes = ["*.sh", "*.bash", "*.envrc", "*.envrc.*"]
  '';
in
{
  languages.odin = {
    enable = true;
    lsp.enable = true;
  };

  scripts.format = {
    description = "Format Odin, Nix, and shell files";
    packages = with pkgs; [
      nixfmt
      shfmt
      treefmt
    ];
    exec = ''
      unset PRJ_ROOT
      exec treefmt --config-file="${treefmtConfig}" --tree-root="$DEVENV_ROOT" "$@"
    '';
  };
}
