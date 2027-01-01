{
  # Caps Lock is Escape when tapped and Control when used with another key.
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings = {
        main.capslock = "overload(control, esc)";
        # Both physical Control and held Caps Lock activate this layer.
        control.m = "enter";
      };
    };
  };
}
