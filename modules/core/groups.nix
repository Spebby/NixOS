_: {
  my.batteries.privileged-user.user = { config, ... }: {
    extraGroups = config.users.privilegedGroups;
  };
}
