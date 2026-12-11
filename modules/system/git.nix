{pkgs, ...}: {
  programs.git = {
    enable = true;
    config = {
      safe.directory = "/etc/Frost";
      credential.helper = "${pkgs.gitFull}/bin/git-credential-libsecret";
      init.defaultBranch = "main";
    };
  };
}
