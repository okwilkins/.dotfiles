[
  # (final: prev: {
  #   another-package = ...;
  # })

  (_: prev: {
    # Gamescope 3.17.3 leaves Steam Big Picture at 1280x800. Fixed in 3.17.4:
    # https://github.com/ValveSoftware/gamescope/issues/2645
    gamescope = prev.gamescope.overrideAttrs (
      old:
      prev.lib.optionalAttrs (old.version == "3.17.3") {
        version = "3.17.1";
        src = old.src.override {
          hash = "sha256-+Yb96IjD21zitkviIWsoA6lycNfv9zkb2Q1Yk5xApQA=";
        };
      }
    );
  })
]
