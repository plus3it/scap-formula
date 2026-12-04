scap:
  lookup:
    # Set the SCAP driver. Must be one of 'oscap' or 'scc'.
    driver: oscap

    # Set the filesystem path where scan results will be stored.
    output_dir:

    # Configuration dictionary used to sync content to a system
    content:
      local_dir:  # Local directory to sync scap guides
      source: salt://scap/content/guides
      # Path-pattern (or list of patterns), relative to content.source, that
      # selects the guides to sync. Defaults to this system's SCAP Security
      # Guide files ('openscap/ssg-<product>-*') on Red Hat family systems,
      # and to all guides on Windows. Set to '*' to sync all guides.
      include_pat:

    # Configuration dictionary used by the `oscap` driver.
    oscap:
      ds: ''    # Path to ds.xml, relative to content.local_dir
      profile: common

    # Configuration dictionary used by the `scc` driver.
    scc:
      version: ''
      pkg:
        source: https://url/to/scc.rpm
      guide_patterns:
        # List of path-patterns relative to content.source. These patterns will
        # be matched by globbing '*' to the end, and every match will result in
        # a scap scan using scc.
        - disa/stig-el8
        - disa/stig-ol8
        - disa/stig-el9
        - disa/stig-ol9
