{
  description = "Kubernetes Application Crash Cart";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
  };

  outputs =
    { self, nixpkgs }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
    in
    {
      packages = nixpkgs.lib.genAttrs supportedSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          raw_allowBigPackages = nixpkgs.lib.toLower (builtins.getEnv "FLAKE_ALLOW_BIG_PACKAGES");
          allowBigPackages = if raw_allowBigPackages == "true" then true else false;
          ociLabelSource = builtins.getEnv "FLAKE_OCI_LABEL_SOURCE";
          ociLabelRef = builtins.getEnv "FLAKE_OCI_LABEL_REF";
          ociLabelRevision = builtins.getEnv "FLAKE_OCI_LABEL_REVISION";
        in
        {
          oci-image-content = pkgs.symlinkJoin {
            name = "oci-image-content";
            paths =
              with pkgs;
              [
                # Basic packages to let us comfortably use shell in this container:
                bash # https://www.gnu.org/software/bash/ # GNU Bourne-Again Shell; package for interactive use.
                cacert # Bundle of X.509 certificates of public Certificate Authorities (CA)
                htop # https://github.com/htop-dev/htop # Interactive process viewer
                iana-etc # https://github.com/Mic92/iana-etc # IANA protocol and port number assignments (/etc/protocols and /etc/services)
                procps # https://gitlab.com/procps-ng/procps # Utilities that give information about processes using the /proc filesystem
                uutils-coreutils-noprefix # https://github.com/uutils/coreutils # Cross-platform Rust rewrite of the GNU coreutils

                # Kubernetes-specific CLIs:
                kubectl # https://github.com/kubernetes/kubectl # Kubernetes CLI

                # Networking and system utilities (these will be heavily restricted within a container, but may still be useful):
                iproute2 # https://wiki.linuxfoundation.org/networking/iproute2 # Utilities for controlling TCP/IP networking
                iputils # https://github.com/iputils/iputils # Set of small useful utilities for Linux networking
                libressl # https://www.libressl.org # Free TLS/SSL implementation. Includes `nc`, `ocspcheck` and `openssl` CLIs.
                lsof # https://github.com/lsof-org/lsof # Tool to list open files
                mtr # https://github.com/traviscross/mtr # Network diagnostics tool
                tcpdump # https://www.tcpdump.org/ # Network sniffer
                dnslookup # https://github.com/ameshkov/dnslookup # Simple CLI to make DNS lookups to the specified server

                # Text editors:
                nano # https://www.nano-editor.org/ # Small, user-friendly console text editor
                vim # https://www.vim.org/ # Most popular clone of the VI editor

                # Data manipulation:
                gawk # https://www.gnu.org/software/gawk/ # GNU implementation of the Awk programming language
                jq # https://github.com/jqlang/jq # Lightweight and flexible command-line JSON processor

                # Testing connectors to application:
                curlFull # https://curl.se/ # Command line tool for transferring files with URL syntax
                wget # https://www.gnu.org/software/wget/ # Tool for retrieving files using HTTP, HTTPS, and FTP

                # Traffic capture and generation:
                k6 # https://github.com/grafana/k6 # Modern load testing tool, using Go and JavaScript
                goreplay # https://github.com/probelabs/goreplay # Open-source tool for capturing and replaying live HTTP traffic
              ]
              ++
                # These packages are still useful, but their inclusion brings the total derivation (read: container image)
                # size over the 500MiB Free GitHub Package Registry limit. This limits the ability for others to fork and
                # contribute back to this repository.
                #
                # This page contains the limits for each plan:
                # https://docs.github.com/en/billing/concepts/product-billing/github-packages#free-use-of-github-packages
                #
                # You can re-enable these by setting the `FLAKE_ALLOW_BIG_PACKAGES` environment variable to `true`, e.g.
                # [$] FLAKE_ALLOW_BIG_PACKAGES=true task nix:derive container:test
                nixpkgs.lib.optionals allowBigPackages [
                  k9s # https://github.com/derailed/k9s # Kubernetes CLI To Manage Your Clusters In Style
                  kubectl-gadget # https://github.com/inspektor-gadget/inspektor-gadget # Troubleshoot K8S applications using eBPF
                  stern # https://github.com/stern/stern # Multi pod and container log tailing for Kubernetes
                  nodejs # https://nodejs.org/ # Event-driven I/O framework for the V8 JavaScript engine
                  yq # https://github.com/kislyuk/yq # Command-line YAML/XML/TOML processor
                  har-to-k6 # https://github.com/grafana/har-to-k6 # Converts LI-HAR and HAR to K6 script
                ];
          };

          oci-image = pkgs.dockerTools.buildLayeredImage {
            name = "k8s-crash-cart";

            # We may consider setting the container tag through environment variables at some later date - doing
            # so would require updating a fair bit of the scripting that currently expects a static value.
            tag = "working-copy";

            contents = self.packages.${system}.oci-image-content;

            config = {
              WorkingDir = "/";
              Cmd = [ "/bin/bash" ];
              Labels = {
                # Optional labels to identify the image. The key names follow the OCI convention:
                # https://github.com/opencontainers/image-spec/blob/main/annotations.md
                "org.opencontainers.image.source" = ociLabelSource;
                "org.opencontainers.image.revision" = ociLabelRevision;
                "org.opencontainers.image.ref.name" = ociLabelRef;
                "org.opencontainers.image.title" = "k8s-crash-cart";
                "org.opencontainers.image.description" = "K8S Crash Cart - Tools to debug your K8S applications";
                "org.opencontainers.image.licenses" = "MIT";

              };
            };
          };
        }
      );
    };
}
