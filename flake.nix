# Development environment for building GHC-Condensed with Nix.
#
# Everything comes from ghc.nix <https://gitlab.haskell.org/ghc/ghc.nix>,
# the GHC project's own Nix setup: a bootstrap GHC, cabal-install, alex,
# happy, autotools, and the C libraries GHC links against (gmp, ncurses,
# libffi, libnuma). The default shell is for a fully static compiler, linked
# against musl; `glibc` is for one on glibc. See README.md, section "Nix",
# for usage.
#
# ghc.nix pins its own nixpkgs and bootstrap GHC, but that nixpkgs
# (nixos-25.11) has no GHC newer than 9.12.2, and the bootstrap compiler
# must accept the `data` namespace specifier of import and export lists
# (GHC 9.14), so the nixpkgs is pinned here, to nixos-26.05, and ghc.nix
# follows it for everything else as well. flake.lock pins both; run
# `nix flake update` to move them forward together.
{
  description = "Build environment for GHC-Condensed";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  inputs.ghc-nix.url = "gitlab:ghc/ghc.nix?host=gitlab.haskell.org";
  inputs.ghc-nix.inputs.nixpkgs.follows = "nixpkgs";

  outputs = { ghc-nix, ... }:
    let
      # Settings shared by every shell. The full list of knobs is in the
      # table in ghc.nix's README (bootghc, withLlvm, withDwarf, ...).
      common = {
        bootghc = "ghc914"; # 9.14.1: `data` in import and export lists
        withHadrianDeps = true; # most of Hadrian's deps via Nix
        withDocs = false; # Sphinx + XeLaTeX: see the `docs` shell
        withIde = false; # haskell-language-server: see `ide`
        withZstd = false; # nothing here uses it; ghc.nix has it on
        withDwarf = false; # libdw comes from `elfutilsFor` below instead
      };

      # libdw, for the rts's stack traces, as `withDwarf` would supply it but
      # without zstd: nixpkgs' libdw links libzstd, to read debug sections
      # compressed with it, and every program links the rts, hence libdw. The
      # debuginfod client and server go too, since curl and libarchive bring
      # zstd back.
      elfutilsFor = system:
        let pkgs = ghc-nix.inputs.nixpkgs.legacyPackages.${system};
        in (pkgs.elfutils.override {
          zstd = null;
          enableDebuginfod = false;
        }).overrideAttrs (old: {
          # nixpkgs adds pkg-config with debuginfod only, but configure
          # always needs it.
          nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.pkg-config ];
        });

      # System libraries needed by packages in external-packages/ (see
      # external-packages/README.md), taken from ghc.nix's own nixpkgs so
      # that everything in the shell comes from one snapshot.
      externalLibs = system:
        let
          pkgs = ghc-nix.inputs.nixpkgs.legacyPackages.${system};
          # Cabal asks pkg-config for the libraries of a static link too, and
          # sdl3.pc names twenty that nixpkgs does not propagate. SDL3 is a
          # shared library here, so its file goes without them.
          sdl3 = pkgs.runCommand "sdl3-pkg-config" { } ''
            mkdir -p $out/lib/pkgconfig
            sed '/^\(Requires\|Libs\)\.private:/d' \
              ${pkgs.sdl3.dev}/lib/pkgconfig/sdl3.pc \
              > $out/lib/pkgconfig/sdl3.pc
          '';
        in {
          buildInputs = [ sdl3 ]
            ++ (with pkgs; [ zlib SDL2 openssl fcgi file ]);
          # fsatrace: shake's test suite traces commands through it, as its
          # own CI does. groff: cabal-testsuite's Manpage test pipes `cabal
          # man --raw` through nroff, which the system profile need not have.
          # gdb: the testsuite's T14999 reads debug information with it.
          nativeBuildInputs = with pkgs; [ pkg-config fsatrace groff gdb ];
        };

      # The corpus's C libraries as static musl ones, without SDL2, which
      # nixpkgs does not support there. libmagic's pkg-config file does not
      # name zlib among the libraries to link, which a static libmagic needs.
      # SDL3 has its dummy and offscreen drivers alone: the libraries of the
      # others are shared ones, or refused by nixpkgs for static musl.
      staticLibs = system:
        let
          inherit (ghc-nix.inputs) nixpkgs;
          pkgs = nixpkgs.legacyPackages.${system}.pkgsStatic;
          off = builtins.listToAttrs (map
            (n: { name = "${n}Support"; value = false; })
            [
              "alsa" "dbus" "drm" "ibus" "jack" "libdecor" "libudev" "libusb"
              "opengl" "pipewire" "pulseaudio" "tray" "vulkan" "wayland" "x11"
            ]);
        in {
          inherit (pkgs) zlib openssl fcgi numactl;
          sdl3 = (pkgs.callPackage
            "${nixpkgs}/pkgs/by-name/sd/sdl3/package.nix" off).overrideAttrs
            (old: {
              doCheck = false;
              outputs = [ "lib" "dev" "out" ];
              postInstall = "";
              cmakeFlags = old.cmakeFlags ++ [
                "-DSDL_TESTS=OFF"
                "-DSDL_INSTALL_TESTS=OFF"
                "-DSDL_TEST_LIBRARY=OFF"
              ];
            });
          file = pkgs.file.overrideAttrs (old: {
            postFixup = (old.postFixup or "") + ''
              sed -i 's|^Libs:.*|& -L${pkgs.zlib}/lib -lz|' \
                $dev/lib/pkgconfig/libmagic.pc
            '';
          });
        };

      # The shell for a compiler linked against glibc, with shared libraries.
      mkGlibcShell = system: extra:
        let
          elfutils = elfutilsFor system;
          linux = ghc-nix.inputs.nixpkgs.legacyPackages.${system}.stdenv.isLinux;
          optionals = cond: xs: if cond then xs else [ ];
        in
        (ghc-nix.legacy ({ inherit system; } // common // extra)).overrideAttrs
          (old: {
            CONFIGURE_ARGS = old.CONFIGURE_ARGS ++ optionals linux [
              "--with-libdw-includes=${elfutils.dev}/include"
              "--with-libdw-libraries=${elfutils.out}/lib"
              "--enable-dwarf-unwind"
            ];
            shellHook = old.shellHook + (if linux then ''
              export LD_LIBRARY_PATH="$LD_LIBRARY_PATH:${elfutils.out}/lib"
            '' else "");
            buildInputs = (old.buildInputs or [ ])
              ++ optionals linux [ elfutils ]
              ++ (externalLibs system).buildInputs;
            nativeBuildInputs = (old.nativeBuildInputs or [ ])
              ++ (externalLibs system).nativeBuildInputs;
          });

      # The shell for a fully static compiler, linked against musl, whose
      # programs can be fully static too (Hadrian's fully_static flavour). The
      # bootstrap compiler is the usual one, on glibc, since nixpkgs caches
      # no GHC that runs on musl: configure takes stage 0's C compiler from
      # it, and musl's, which makes the later stages, from CC. That is no
      # cross build, as the programs run on this machine, and Hadrian
      # cannot tell linux from linux-musl, so --target is dropped again.
      # The C libraries are static ones (pkgsStatic). libdw is left out:
      # nixpkgs' elfutils does not evaluate for static musl.
      mkStaticShell = system: extra:
        (ghc-nix.legacy ({ inherit system; } // common // {
          crossTarget = "x86_64-unknown-linux-musl";
          # clang, which only the LLVM backend uses, stays the host's: the
          # static one is not cached, and brings a build of GCC and LLVM.
          crossPkgsFor = pkgs: pkgs.pkgsStatic // {
            inherit (pkgs) llvmPackages_20;
          };
          # ghc.nix would put the glibc libnuma into the shell, and look for
          # the static one's header in the wrong output.
          withNuma = false;
        } // extra)).overrideAttrs (old: {
          CONFIGURE_ARGS = builtins.filter
            (a: builtins.match "--target=.*" a == null) old.CONFIGURE_ARGS
            ++ [
              "--enable-numa"
              "--with-libnuma-includes=${(staticLibs system).numactl.dev}/include"
              "--with-libnuma-libraries=${(staticLibs system).numactl.out}/lib"
            ];
          # The testsuite's performance metrics are recorded and compared
          # under this name, apart from the glibc build's ("local").
          TEST_ENV = "musl";
          # pkg-config would find a build tool's glibc libmagic first.
          buildInputs = (old.buildInputs or [ ])
            ++ builtins.attrValues (staticLibs system);
          shellHook = old.shellHook + ''
            export PKG_CONFIG_PATH="${(staticLibs system).file.dev}/lib/pkgconfig:$PKG_CONFIG_PATH"
            # For a configure script, which does not ask pkg-config. The
            # rts's own is not told where libnuma's headers are.
            export NIX_CFLAGS_COMPILE_x86_64_unknown_linux_musl="-isystem ${(staticLibs system).zlib.dev}/include -isystem ${(staticLibs system).numactl.dev}/include"
            export NIX_LDFLAGS_x86_64_unknown_linux_musl="-L${(staticLibs system).zlib}/lib"
          '';
          # No fsatrace, whose library, preloaded into every process, is a
          # glibc one: shake's tests do without it.
          nativeBuildInputs = (old.nativeBuildInputs or [ ])
            ++ builtins.filter (p: (p.pname or "") != "fsatrace")
              (externalLibs system).nativeBuildInputs;
        });
    in
    {
      devShells = ghc-nix.lib.perSystem (system: {
        # Enough to boot, configure and build the compiler, a fully static
        # one.
        default = mkStaticShell system { };
        # Adds haskell-language-server and clangd.
        ide = mkStaticShell system { withIde = true; };
        # Adds the tools needed to build the user's guide and haddocks.
        docs = mkStaticShell system { withDocs = true; };
        # The same without musl, for a compiler linked against glibc, which
        # can build and load shared Haskell libraries. Configure it in a
        # worktree of its own.
        glibc = mkGlibcShell system { };
        # The tutorial's site (tutorial/README.md): pandoc, Ruby and
        # Pagefind, and the stock cabal-install, alex and happy that the
        # examples built with cabal start from. Checking the examples
        # needs a built compiler, which links outside this shell as well.
        tutorial =
          let pkgs = ghc-nix.inputs.nixpkgs.legacyPackages.${system};
          in pkgs.mkShell {
            packages = with pkgs; [
              pandoc pagefind ruby cabal-install haskellPackages.alex
              haskellPackages.happy
            ];
          };
      });
    };
}
