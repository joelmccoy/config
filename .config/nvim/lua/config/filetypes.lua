local function helm_filetype(filetype)
  return function(path)
    if vim.fs.root(path, "Chart.yaml") then
      return filetype
    end
  end
end

vim.filetype.add({
  extension = {
    tf = "terraform",
    tofu = "terraform",
    tofuvars = "terraform-vars",
  },
  pattern = {
    [".*/templates/.*"] = helm_filetype("helm"),
    [".*/values.*%.yaml"] = helm_filetype("yaml.helm-values"),
  },
})
