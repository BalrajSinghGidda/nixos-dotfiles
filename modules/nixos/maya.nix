{ pkgs, ... }:
{
  # Maya Brooks (Corner Table knowledge Muse) — scoped remote access,
  # successor to the old Arch-era "hermoine" user. Least access: no
  # wheel/sudo, SSH key auth only, write access limited to her
  # workspace and Balraj's Notes via ACLs below.
  users.users.maya = {
    isNormalUser = true;
    description = "Maya Brooks (Corner Table)";
    shell = pkgs.bash;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDr4LeTVo3qo146U1LLkUXjavmQw7LDyoUq6nRCHHcOd maya-brooks@nixos-btw"
    ];
  };

  # Workspace + notes access, recreated declaratively so a reinstall
  # or home restore cannot silently drop them again.
  systemd.tmpfiles.rules = [
    "d /home/balraj/maya-space 2775 balraj users -"
    "d /home/balraj/maya-space/projects 2775 balraj users -"
    "d /home/balraj/Notes 2775 balraj users -"
    "d /home/balraj/maya-space/books 2775 balraj users -"
    "d /home/balraj/maya-space/projects/ryopages 2775 balraj users -"
    "d /home/balraj/maya-space/projects/ryonotes 2775 balraj users -"
    "a+ /home/balraj/maya-space - - - - user:maya:rwx,default:user:maya:rwx"
    "a+ /home/balraj/maya-space/projects - - - - user:maya:rwx,default:user:maya:rwx"
    "a+ /home/balraj/Notes - - - - user:maya:rwx,default:user:maya:rwx"
    "a+ /home/balraj/maya-space/books - - - - user:maya:rwx,default:user:maya:rwx"
    "a+ /home/balraj/maya-space/projects/ryopages - - - - user:maya:rwx,default:user:maya:rwx"
    "a+ /home/balraj/maya-space/projects/ryonotes - - - - user:maya:rwx,default:user:maya:rwx"
    "d /home/maya/.config/git 0755 maya users -"
    "f+ /home/maya/.config/git/config 0644 maya users - [user]\\n\\tname = Maya Brooks\\n\\temail = anonystargamerz@gmail.com\\n[safe]\\n\\tdirectory = /home/balraj/maya-space/projects/ryopages\\n\\tdirectory = /home/balraj/maya-space/projects/ryonotes\\n"
  ];
}
