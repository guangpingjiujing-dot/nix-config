{ gitName, gitEmail, ... }:

{
  programs.git = {
    enable = true;
    settings.user.name = gitName;
    settings.user.email = gitEmail;
    settings.init.defaultBranch = "main";
    settings.core.quotepath = false;
    settings.core.pager = "nvim -R -M -c 'setlocal ft=diff buftype=nofile bufhidden=wipe' -c 'nnoremap <buffer> q :q!<CR>' -";
    settings.color.pager = false;
    settings.status.showUntrackedFiles = "all";
    settings.diff.colorMoved = "default";
  };
}
