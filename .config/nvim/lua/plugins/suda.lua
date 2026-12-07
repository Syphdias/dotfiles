return {
  "lambdalisue/suda.vim",
  cmd = { "SudaRead", "SudaWrite" },
  event = {
    "BufReadCmd suda://*",
    "FileReadCmd suda://*",
    "BufWriteCmd suda://*",
    "FileWriteCmd suda://*",
  },
}
