return {
  cmd = { "nil" },
  filetypes = { "nix" },
  root_markers = { "flake.nix", ".git" },
  settings = {
    ["nil"] = {
      nix = {
        flake = {
          -- 手元にない flake の入力を、確認を出さずに取得する
          autoArchive = true,
        },
      },
    },
  },
}
