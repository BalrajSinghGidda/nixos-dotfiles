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
      # Maya's public key goes here (Clara is collecting it).
    ];
  };

  # Workspace + notes access, recreated declaratively so a reinstall
  # or home restore cannot silently drop them again.
  systemd.tmpfiles.rules = [
    "d /home/balraj/maya-space 2775 balraj users -"
    "d /home/balraj/maya-space/projects 2775 balraj users -"
    "d /home/balraj/Notes 2775 balraj users -"
    "a+ /home/balraj/maya-space - - - - user:maya:rwx,default:user:maya:rwx"
    "a+ /home/balraj/maya-space/projects - - - - user:maya:rwx,default:user:maya:rwx"
    "a+ /home/balraj/Notes - - - - user:maya:rwx,default:user:maya:rwx"
  ];
}
